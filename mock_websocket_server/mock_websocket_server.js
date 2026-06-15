/**
 * Mock API + WebSocket Server (Multi-user version)
 * -------------------------------------------------------------------
 * এই সার্ভার দুটো কাজ করে:
 *   1) HTTP API  -> /api/auth/register , /api/auth/login
 *   2) WebSocket -> messageList, fetchChats, message
 *
 * পরিবর্তন (আগের ভার্সন থেকে):
 *   - আগে chatUsers শুধু user1 (Rakib) আর user2 (Sumon) এ হার্ডকোড করা ছিল
 *   - authenticate এ token check করতো শুধু "user1"/"user2" string আছে কিনা,
 *     তাই নতুন register করা যেকোনো user fallback হয়ে user1 (Rakib) হয়ে যেত
 *   - এখন token থেকে real userId বের করা হয় (mock-token-<userId>-<timestamp>)
 *   - messageList এখন সব registered user কে contact list এ দেখায়
 *   - message/fetchChats এখন যেকোনো দুই user এর মধ্যে কাজ করে
 *
 * Install:
 *   npm install express cors ws
 *
 * Run:
 *   node mock_websocket_server.js
 *
 * Flutter থেকে call করার URL:
 *   - HTTP (emulator):      http://10.0.2.2:5005/api/auth/login
 *   - WebSocket (emulator): ws://10.0.2.2:5005
 *
 *   - Real device হলে http:// আর ws:// এর জায়গায় তোমার PC এর LAN IP দিবে
 *     যেমন: http://192.168.0.105:5005/api/auth/login
 */

const express = require('express');
const cors = require('cors');
const http = require('http');
const WebSocket = require('ws');

const PORT = 5005;

const app = express();
app.use(cors());
app.use(express.json());

// ---------------------------------------------------------------
// In-memory "database"
// ---------------------------------------------------------------
let users = [
  // ডেমো ইউজার, চাইলে দিয়ে লগইন টেস্ট করতে পারো
  {
    id: 'user1',
    fullName: 'Rakib',
    email: 'rakib@test.com',
    password: '12345678',
    profileImage: '',
  },
  {
    id: 'user2',
    fullName: 'Sumon',
    email: 'sumon@test.com',
    password: '12345678',
    profileImage: '',
  },
];

let nextUserId = 3;

function generateToken(userId) {
  // আসল backend এ JWT হবে, এখানে শুধু demo এর জন্য
  // format: mock-token-<userId>-<timestamp>  --> userId এখান থেকেই parse হবে
  return `mock-token-${userId}-${Date.now()}`;
}

// token থেকে userId বের করা (mock-token-<userId>-<timestamp>)
function getUserIdFromToken(token) {
  if (!token || typeof token !== 'string') return null;
  const parts = token.split('-');
  if (parts.length >= 4 && parts[0] === 'mock' && parts[1] === 'token') {
    const userId = parts[2];
    if (users.find((u) => u.id === userId)) return userId;
  }
  return null;
}

// public info (password ছাড়া) - chat এ দেখানোর জন্য
function getUserPublicInfo(userId) {
  const u = users.find((x) => x.id === userId);
  if (!u) return null;
  return {
    id: u.id,
    fullName: u.fullName,
    email: u.email,
    profileImage: u.profileImage,
  };
}

// ---------------------------------------------------------------
// HTTP API Routes
// ---------------------------------------------------------------

// REGISTER
app.post('/api/auth/register', (req, res) => {
  const { fullName, email, password } = req.body;

  console.log('Register request:', req.body);

  if (!fullName || !email || !password) {
    return res.status(400).json({
      success: false,
      message: 'fullName, email, password সব দিতে হবে',
    });
  }

  const existing = users.find((u) => u.email === email);
  if (existing) {
    return res.status(409).json({
      success: false,
      message: 'এই ইমেইল দিয়ে আগেই account আছে',
    });
  }

  const newUser = {
    id: 'user' + nextUserId++,
    fullName,
    email,
    password,
    profileImage: '',
  };
  users.push(newUser);

  console.log('New user registered ->', newUser.id, newUser.fullName);

  return res.status(201).json({
    success: true,
    message: 'Registration successful',
    data: {
      token: generateToken(newUser.id),
      user: {
        id: newUser.id,
        fullName: newUser.fullName,
        email: newUser.email,
        profileImage: newUser.profileImage,
      },
    },
  });
});

// LOGIN
app.post('/api/auth/login', (req, res) => {
  const { email, password } = req.body;

  console.log('Login request:', req.body);

  const user = users.find((u) => u.email === email && u.password === password);

  if (!user) {
    return res.status(401).json({
      success: false,
      message: 'Email বা Password ভুল',
    });
  }

  return res.status(200).json({
    success: true,
    message: 'Login successful',
    data: {
      token: generateToken(user.id),
      user: {
        id: user.id,
        fullName: user.fullName,
        email: user.email,
        profileImage: user.profileImage,
      },
    },
  });
});

// (ঐচ্ছিক) সব user এর লিস্ট দেখার জন্য - debug এর কাজে লাগবে
app.get('/api/users', (req, res) => {
  return res.json({
    success: true,
    data: users.map((u) => getUserPublicInfo(u.id)),
  });
});

// ---------------------------------------------------------------
// HTTP + WebSocket একসাথে একই port এ চালানো
// ---------------------------------------------------------------
const server = http.createServer(app);
const wss = new WebSocket.Server({ server });

let chatHistory = [];
const clients = new Map(); // userId -> ws

wss.on('connection', (ws) => {
  let currentUserId = null;
  console.log('New websocket client connected');

  ws.on('message', (raw) => {
    let msg;
    try {
      msg = JSON.parse(raw.toString());
    } catch (e) {
      console.log('Invalid JSON:', raw.toString());
      return;
    }

    console.log('WS Received ->', msg);

    switch (msg.event) {
      case 'authenticate': {
        // token থেকে real userId বের করা হচ্ছে
        const userIdFromToken = getUserIdFromToken(msg.token);
        currentUserId = userIdFromToken || users[0].id;

        clients.set(currentUserId, ws);
        console.log(`Authenticated as ${currentUserId} (${getUserPublicInfo(currentUserId)?.fullName})`);
        break;
      }

      case 'messageList': {
        if (!currentUserId) currentUserId = users[0].id;

        // currentUserId ছাড়া বাকি সব registered user-কে contact হিসেবে দেখানো হবে
        const others = users.filter((u) => u.id !== currentUserId);

        const rooms = others.map((other) => {
          const related = chatHistory.filter(
            (c) =>
              (c.senderId === currentUserId && c.receiverId === other.id) ||
              (c.senderId === other.id && c.receiverId === currentUserId)
          );

          const lastMessage =
            related[related.length - 1] || {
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

        ws.send(
          JSON.stringify({
            event: 'messageList',
            data: rooms,
          })
        );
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

        const sender = getUserPublicInfo(currentUserId) || { fullName: 'Me', profileImage: '' };
        const receiver = getUserPublicInfo(receiverId) || { fullName: 'User', profileImage: '' };

        const newMsg = {
          senderId: currentUserId,
          receiverId,
          message: msg.message,
          files: msg.files || [],
          createdAt: new Date().toISOString(),
          timestamp: new Date().toISOString(),
          senderFullName: sender.fullName,
          senderProfileImage: sender.profileImage,
          receiverFullName: receiver.fullName,
          receiverProfileImage: receiver.profileImage,
        };

        chatHistory.push(newMsg);

        // sender কে নিজের পাঠানো মেসেজ confirm করা
        ws.send(JSON.stringify({ event: 'NEW_MESSAGE', data: newMsg }));

        // receiver যদি অনলাইন থাকে, তাকেও পাঠানো (real-time)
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

  ws.on('close', () => {
    if (currentUserId) {
      clients.delete(currentUserId);
      console.log(`${currentUserId} disconnected`);
    }
  });
});

server.listen(PORT, () => {
  console.log(`✅ Mock API + WebSocket server running on port ${PORT}`);
  console.log(`   HTTP:      http://localhost:${PORT}/api/auth/login`);
  console.log(`                http://localhost:${PORT}/api/auth/register`);
  console.log(`                http://localhost:${PORT}/api/users`);
  console.log(`   WebSocket: ws://localhost:${PORT}`);
  console.log(`   Emulator হলে 10.0.2.2 use করো, real device হলে LAN IP`);
});
