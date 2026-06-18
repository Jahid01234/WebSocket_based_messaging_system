/**
 * Mock API + WebSocket Server (Multi-user + Image Upload version)
 * -------------------------------------------------------------------
 * HTTP API:
 *   POST /api/auth/register
 *   POST /api/auth/login
 *   POST /api/chats/image-upload   ← নতুন (multipart/form-data, field: "images")
 *   GET  /api/users
 *   GET  /uploads/<filename>       ← uploaded image serve করা
 *
 * WebSocket:  messageList, fetchChats, message
 *
 * Install:
 *   npm install express cors ws multer uuid
 *
 * Run:
 *   node mock_websocket_server.js
 *
 * Flutter থেকে call করার URL:
 *   - HTTP (emulator):      http://10.0.2.2:5005/api/auth/login
 *   - WebSocket (emulator): ws://10.0.2.2:5005
 *   - Real device:          http://<LAN_IP>:5005/...
 */

/**
 * Mock API + WebSocket Server (Multi-user + Image Upload version)
 * -------------------------------------------------------------------
 * HTTP API:
 *   POST /api/auth/register
 *   POST /api/auth/login
 *   POST /api/chats/image-upload   ← নতুন (multipart/form-data, field: "images")
 *   GET  /api/users
 *   GET  /uploads/<filename>       ← uploaded image serve করা
 *
 * WebSocket:  messageList, fetchChats, message
 *
 * Install:
 *   npm install express cors ws multer
 *
 * Run:
 *   node mock_websocket_server.js
 *
 * Flutter থেকে call করার URL:
 *   - HTTP (emulator):      http://10.0.2.2:5005/api/auth/login
 *   - WebSocket (emulator): ws://10.0.2.2:5005
 *   - Real device:          http://<LAN_IP>:5005/...
 */

const express  = require('express');
const cors     = require('cors');
const http     = require('http');
const WebSocket = require('ws');
const multer   = require('multer');
const path     = require('path');
const fs       = require('fs');
const { randomUUID } = require('crypto'); // Node.js built-in, no install needed

const PORT = 5005;

// ---------------------------------------------------------------
// Uploads ফোল্ডার তৈরি (না থাকলে)
// ---------------------------------------------------------------
const UPLOADS_DIR = path.join(__dirname, 'uploads');
if (!fs.existsSync(UPLOADS_DIR)) {
  fs.mkdirSync(UPLOADS_DIR, { recursive: true });
}

// ---------------------------------------------------------------
// Multer config — disk storage, original extension রাখা হবে
// ---------------------------------------------------------------
const storage = multer.diskStorage({
  destination: (_req, _file, cb) => cb(null, UPLOADS_DIR),
  destination: (_req, _file, cb) => cb(null, UPLOADS_DIR),
  filename: (_req, file, cb) => {
    const ext  = path.extname(file.originalname) || '.jpg';
    const name = `img_${randomUUID()}${ext}`;
    cb(null, name);
  },
});

const upload = multer({
  storage,
  limits: { fileSize: 10 * 1024 * 1024 }, // সর্বোচ্চ 10 MB
  fileFilter: (_req, file, cb) => {
    const allowed = ['image/jpeg', 'image/png', 'image/gif', 'image/webp'];
    if (allowed.includes(file.mimetype)) {
      cb(null, true);
    } else {
      cb(new Error('শুধু image file (jpg/png/gif/webp) accept করা হবে'));
    }
  },
});

// ---------------------------------------------------------------
// Express app
// ---------------------------------------------------------------
const app = express();
app.use(cors());
app.use(express.json());

// /uploads/<file> — static serve (Flutter থেকে image দেখাতে)
app.use('/uploads', express.static(UPLOADS_DIR));

// ---------------------------------------------------------------
// In-memory "database"
// ---------------------------------------------------------------
let users = [
  { id: 'user1', fullName: 'Rakib', email: 'rakib@test.com', password: '12345678', profileImage: '' },
  { id: 'user2', fullName: 'Sumon', email: 'sumon@test.com', password: '12345678', profileImage: '' },
];
let nextUserId = 3;

function generateToken(userId) {
  return `mock-token-${userId}-${Date.now()}`;
}

function getUserIdFromToken(token) {
  if (!token || typeof token !== 'string') return null;
  const parts = token.split('-');
  if (parts.length >= 4 && parts[0] === 'mock' && parts[1] === 'token') {
    const userId = parts[2];
    if (users.find((u) => u.id === userId)) return userId;
  }
  return null;
}

function getUserPublicInfo(userId) {
  const u = users.find((x) => x.id === userId);
  if (!u) return null;
  return { id: u.id, fullName: u.fullName, email: u.email, profileImage: u.profileImage };
}

// ---------------------------------------------------------------
// HTTP Routes
// ---------------------------------------------------------------

// REGISTER
app.post('/api/auth/register', (req, res) => {
  const { fullName, email, password } = req.body;
  console.log('Register request:', req.body);

  if (!fullName || !email || !password)
    return res.status(400).json({ success: false, message: 'fullName, email, password সব দিতে হবে' });

  if (users.find((u) => u.email === email))
    return res.status(409).json({ success: false, message: 'এই ইমেইল দিয়ে আগেই account আছে' });

  const newUser = { id: 'user' + nextUserId++, fullName, email, password, profileImage: '' };
  users.push(newUser);
  console.log('New user registered ->', newUser.id, newUser.fullName);

  return res.status(201).json({
    success: true,
    message: 'Registration successful',
    data: { token: generateToken(newUser.id), user: getUserPublicInfo(newUser.id) },
  });
});

// LOGIN
app.post('/api/auth/login', (req, res) => {
  const { email, password } = req.body;
  console.log('Login request:', req.body);

  const user = users.find((u) => u.email === email && u.password === password);
  if (!user)
    return res.status(401).json({ success: false, message: 'Email বা Password ভুল' });

  return res.status(200).json({
    success: true,
    message: 'Login successful',
    data: { token: generateToken(user.id), user: getUserPublicInfo(user.id) },
  });
});

// ---------------------------------------------------------------
// IMAGE UPLOAD  →  POST /api/chats/image-upload
// ---------------------------------------------------------------

app.post(
  '/api/chats/image-upload',
  upload.array('images', 5), // field name: "images", সর্বোচ্চ ৫টা
  (req, res) => {
    // Token check (optional but good practice)
    const authHeader = req.headers['authorization'] || '';
    const token = authHeader.startsWith('Bearer ') ? authHeader.slice(7) : authHeader;
    const userId = getUserIdFromToken(token);

    if (!userId) {
      // Uploaded files মুছে দাও
      (req.files || []).forEach((f) => fs.unlink(f.path, () => {}));
      return res.status(401).json({ success: false, message: 'Unauthorized' });
    }

    if (!req.files || req.files.length === 0) {
      return res.status(400).json({ success: false, message: 'কোনো image পাওয়া যায়নি' });
    }

    // File গুলোর public URL বানানো
    // emulator এ 10.0.2.2, real device এ LAN IP লাগবে
    // এখানে req.hostname দিয়ে চেষ্টা করছি — emulator এ কাজ না করলে hardcode করো
    const host = req.headers['x-forwarded-host'] || req.headers.host || `localhost:${PORT}`;
    const protocol = req.headers['x-forwarded-proto'] || 'http';

    const urls = req.files.map(
      (f) => `${protocol}://${host}/uploads/${f.filename}`
    );

    console.log(`Image upload by ${userId}:`, urls);

    return res.status(200).json({ success: true, data: urls });
  }
);

// Multer error handler
app.use((err, _req, res, _next) => {
  if (err instanceof multer.MulterError || err.message) {
    return res.status(400).json({ success: false, message: err.message });
  }
  res.status(500).json({ success: false, message: 'Server error' });
});

// DEBUG: সব user দেখা
app.get('/api/users', (_req, res) => {
  return res.json({ success: true, data: users.map((u) => getUserPublicInfo(u.id)) });
});

// ---------------------------------------------------------------
// HTTP + WebSocket একসাথে একই port
// ---------------------------------------------------------------
const server = http.createServer(app);
const wss = new WebSocket.Server({ server });

let chatHistory = [];
const clients = new Map(); // userId -> ws
const lastSeen = new Map();

function broadcast(data, excludeUserId = null) {
  clients.forEach((clientWs, userId) => {
    if (userId !== excludeUserId && clientWs.readyState === WebSocket.OPEN) {
      clientWs.send(JSON.stringify(data));
    }
  });
}

// ---------------------------------------------------------------
// WebSocket
// ---------------------------------------------------------------
wss.on('connection', (ws) => {
  let currentUserId = null;
  console.log('New websocket client connected');

  ws.on('message', (raw) => {
    let msg;
    try { msg = JSON.parse(raw.toString()); }
    catch (e) { console.log('Invalid JSON:', raw.toString()); return; }

    console.log('WS Received ->', msg);

    switch (msg.event) {
      case 'authenticate': {
        const userIdFromToken = getUserIdFromToken(msg.token);
        currentUserId = userIdFromToken || users[0].id;
        clients.set(currentUserId, ws);
        console.log(`Authenticated as ${currentUserId} (${getUserPublicInfo(currentUserId)?.fullName})`);

        broadcast({
            event: 'USER_STATUS',
            userId: currentUserId,
            isOnline: true,
            lastSeen: null
          }, currentUserId);
        break;
      }

      case 'messageList': {
        if (!currentUserId) currentUserId = users[0].id;
        const others = users.filter((u) => u.id !== currentUserId);

        const rooms = others.map((other) => {
          const related = chatHistory.filter(
            (c) =>
              (c.senderId === currentUserId && c.receiverId === other.id) ||
              (c.senderId === other.id && c.receiverId === currentUserId)
          );

          const lastMessage = related[related.length - 1] || {
            senderId: other.id,
            message: 'Hi! Start the conversation 👋',
            createdAt: new Date().toISOString(),
          };

          return {
            roomId: 'room_' + [currentUserId, other.id].sort().join('_'),
            users: [getUserPublicInfo(currentUserId), getUserPublicInfo(other.id)],
            lastMessage,
          };
        });

        ws.send(JSON.stringify({ event: 'messageList', data: rooms }));
        break;
      }

      case 'fetchChats': {
        if (!currentUserId) currentUserId = users[0].id;
        const receiverId = msg.receiverId;

        const history = chatHistory.filter(
          (c) =>
            (c.senderId === currentUserId && c.receiverId === receiverId) ||
            (c.senderId === receiverId && c.receiverId === currentUserId)
        );

        ws.send(JSON.stringify({ event: 'fetchChats', data: history }));
        break;
      }

      case 'message': {
        if (!currentUserId) currentUserId = users[0].id;
        const receiverId = msg.receiverId;

        const sender   = getUserPublicInfo(currentUserId) || { fullName: 'Me',   profileImage: '' };
        const receiver = getUserPublicInfo(receiverId)    || { fullName: 'User',  profileImage: '' };

        const newMsg = {
          senderId:             currentUserId,
          receiverId,
          message:              msg.message,
          files:                msg.files || [],   // image URL array
          createdAt:            new Date().toISOString(),
          timestamp:            new Date().toISOString(),
          senderFullName:       sender.fullName,
          senderProfileImage:   sender.profileImage,
          receiverFullName:     receiver.fullName,
          receiverProfileImage: receiver.profileImage,
        };

        chatHistory.push(newMsg);

        ws.send(JSON.stringify({ event: 'NEW_MESSAGE', data: newMsg }));

        const receiverWs = clients.get(receiverId);
        if (receiverWs && receiverWs.readyState === WebSocket.OPEN) {
          receiverWs.send(JSON.stringify({ event: 'NEW_MESSAGE', data: newMsg }));
        }
        break;
      }

      default:
        console.log('Unhandled event:', msg.event);
    }
  });

//  ws.on('close', () => {
//    if (currentUserId) {
//      clients.delete(currentUserId);
//      lastSeen.set(currentUserId, new Date().toISOString());
//      console.log(`${currentUserId} disconnected`);
//      broadcast({
//            event: 'USER_STATUS',
//            userId: currentUserId,
//            isOnline: false,
//            lastSeen: new Date().toISOString()
//          });
//    }
//  });
ws.on('close', () => {
  if (currentUserId) {
    clients.delete(currentUserId);
    const now = new Date().toISOString();
    lastSeen.set(currentUserId, now);
    console.log(`${currentUserId} disconnected`);

    // ✅ সব connected client কে পাঠাও (exclude ছাড়া)
    clients.forEach((clientWs) => {
      if (clientWs.readyState === WebSocket.OPEN) {
        clientWs.send(JSON.stringify({
          event: 'USER_STATUS',
          userId: currentUserId,
          isOnline: false,
          lastSeen: now
        }));
      }
    });
  }
});
});

server.listen(PORT, () => {
  console.log(`✅ Mock API + WebSocket + Image Upload server on port ${PORT}`);
  console.log(`   HTTP:       http://localhost:${PORT}/api/auth/login`);
  console.log(`               http://localhost:${PORT}/api/auth/register`);
  console.log(`               http://localhost:${PORT}/api/chats/image-upload  ← NEW`);
  console.log(`               http://localhost:${PORT}/uploads/<filename>       ← image view`);
  console.log(`   WebSocket:  ws://localhost:${PORT}`);
  console.log(`   Emulator:   10.0.2.2 use করো, Real device: LAN IP`);
});
