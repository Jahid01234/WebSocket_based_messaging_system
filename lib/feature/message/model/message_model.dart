// Models
class User {
  final String id;
  final String name;
  final String avatar;
  final bool isOnline;

  User({
    required this.id,
    required this.name,
    required this.avatar,
    this.isOnline = false,
  });
}

class Message {
  final String id;
  final String senderId;
  final String receiverId;
  final String content;
  final DateTime timestamp;
  final bool isRead;
  final bool isSentByMe;

  Message({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.timestamp,
    this.isRead = false,
    this.isSentByMe = false,
  });
}

class ChatConversation {
  final String id;
  final User user;
  final Message? lastMessage;
  final int unreadCount;

  ChatConversation({
    required this.id,
    required this.user,
    this.lastMessage,
    this.unreadCount = 0,
  });
}

class AppNotification {
  final String id;
  final String title;
  final String body;
  final String type;
  final DateTime timestamp;
  final bool isRead;
  final Map<String, dynamic>? data;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.timestamp,
    this.isRead = false,
    this.data,
  });
}

class ChatMessage {
  final String userName;
  final String? text;
  final String? imageUrl;
  final String time;
  final bool isMe;
  final String profileUrl;
  final bool isTyping;

  ChatMessage({
    required this.userName,
    this.text,
    this.imageUrl,
    required this.time,
    required this.isMe,
    required this.profileUrl,
    this.isTyping = false,
  });
}