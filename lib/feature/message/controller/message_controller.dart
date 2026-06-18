import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/http.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:websocket_based_messaging_system/core/network_caller/end_points.dart';
import 'package:websocket_based_messaging_system/core/service_class/local_service/shared_preferences_helper.dart';
import 'package:websocket_based_messaging_system/core/service_class/web_socket_service/web_socket_service.dart';
import 'package:websocket_based_messaging_system/feature/message/model/message_model.dart';


class MessageController extends GetxController {
  final WebSocketService _webSocketService = WebSocketService();
  final TextEditingController messageController = TextEditingController();
  final RxList<ChatMessage> chatMessages = <ChatMessage>[].obs;
  var conversations = <ChatConversation>[].obs;
  var messages = <String, List<Message>>{}.obs;
  var isLoading = false.obs;

  Timer? _lastSeenTimer;
  final RxInt _timerTick = 0.obs;
  var selectedImagePath = "".obs;
  String currentUserId = '';
  String currentUserName = '';
  String currentUserProfileImage = '';
  String currentReceiverName = '';
  final ImagePicker _imagePicker = ImagePicker();
  final RxList<Map<String, dynamic>> messagesList = <Map<String, dynamic>>[].obs;
  final RxMap<String, bool> onlineStatus = <String, bool>{}.obs;
  final RxMap<String, String> lastSeenMap = <String, String>{}.obs;




  @override
  void onInit() async {
    super.onInit();
    debugPrint("currentUserId: $currentUserId");
    authentication();
  }

  // authentication part........................................................
  Future<void> authentication() async {
    final userData = await SharePref.getUserData();

    currentUserId = userData?['id'] ?? '';
    currentUserName = userData?['fullName'] ?? 'Me';
    currentUserProfileImage = userData?['profileImage'] ?? '';
    final token = userData?['token'] ?? '';

    if (kDebugMode) {
      print("Token: $token");
      print("Current User ID: $currentUserId");
    }

    _webSocketService.connect(Urls.webSocketUrl, token);
    _webSocketService.sendMessage("messageList");

    _webSocketService.onMessageReceived = (message) {
      if (kDebugMode) {
        print("Received socket message in controller: $message");
      }

      if (message['event'] == 'USER_STATUS') {
        final userId = message['userId'];
        final isOnline = message['isOnline'] ?? false;
        if (userId != null) {
          onlineStatus[userId] = isOnline;
          if (!isOnline) {
            final lastSeenValue = message['lastSeen'] as String? ?? DateTime.now().toUtc().toIso8601String();
            lastSeenMap[userId] = lastSeenValue;
            if (kDebugMode) print("Last seen saved: $lastSeenValue");
          } else {
            lastSeenMap.remove(userId);
          }
        }
      }

      if (message['event'] == 'messageList') {
        List<dynamic> data = message['data'];
        messagesList.assignAll(
          data.map((e) {
            final List<dynamic> users = e['users'] ?? [];
            final lastMessage = e['lastMessage'] ?? {};

            // Pick the user other than the current logged-in user (assuming you know current user id)
            final otherUser = users.firstWhere(
                  (user) => user['id'] != currentUserId,
              orElse: () => users.isNotEmpty ? users.first : {},
            );

            final dateTime =
                DateTime.tryParse(lastMessage['createdAt'] ?? '') ??
                    DateTime.now();

            return {
              'roomId': e['roomId'] ?? '',
              'senderId': lastMessage['senderId'] ?? '',
              'receiverId': otherUser['id'] ?? '',
              'name': otherUser['fullName'] ?? 'Unknown',
              'image': otherUser['profileImage'] ?? '',
              'message': lastMessage['message'] ?? '',
              'isOnline': onlineStatus[otherUser['id']] ?? false,
              'date':
              "${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}",
              'time':
              "${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}",
            };
          }).toList(),
        );
      }

      if (message['event'] == 'fetchChats') {
        List<dynamic> chats = message['data'];

        chatMessages.assignAll(
          chats.map<ChatMessage>((chat) {
            final bool isMe = chat['senderId'] == currentUserId;

            return ChatMessage(
              userName: isMe ? currentUserName : currentReceiverName,
              text: chat['message'],
              imageUrl: (chat['files'] != null && chat['files'].isNotEmpty)
                  ? chat['files'][0]
                  : null,
              time: _formatTime(
                chat['createdAt'] ?? DateTime.now().toIso8601String(),
              ),
              isMe: isMe,
              profileUrl: isMe ? currentUserProfileImage : '',
              isTyping: false,
            );
          }).toList(),
        );
      }




      if (message['event'] == 'NEW_MESSAGE' ||
          message['event'] == 'message' ||
          message['type'] == 'message' ||
          message['event'] == 'MESSAGE_RECEIVED') {
        if (kDebugMode) {
          print("New message received: $message");
        }

        final chat = message['data'] ?? message;

        if (chat['message'] == null || chat['senderId'] == null) {
          return;
        }

        final bool isMe = chat['senderId'] == currentUserId;
        final String otherName = isMe
            ? chat['receiverFullName'] ?? 'User'
            : chat['senderFullName'] ?? 'User';
        final String otherProfile = isMe
            ? chat['receiverProfileImage'] ?? ''
            : chat['senderProfileImage'] ?? '';

        final newMessage = ChatMessage(
          userName: isMe ? currentUserName : otherName,
          text: chat['message'],
          imageUrl: (chat['files'] != null && chat['files'].isNotEmpty)
              ? chat['files'][0]
              : null,
          time: _formatTime(
            chat['timestamp'] ?? DateTime.now().toIso8601String(),
          ),
          isMe: isMe,
          profileUrl: isMe ? currentUserProfileImage : otherProfile,
          isTyping: false,
        );

        chatMessages.add(newMessage);

        chatMessages.refresh();
      }
    };

    _lastSeenTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _timerTick.value++;
    });
  }

  // Fetch message from server part.............................................
  void fetchMessage(String receiverId, String receiverName) {
    currentReceiverName = receiverName;

    if (_webSocketService.channel == null) {
      if (kDebugMode) {
        print("WebSocket channel is not connected.");
      }
      return;
    }

    _webSocketService.channel!.sink.add(
      jsonEncode({"event": "fetchChats", "receiverId": receiverId}),
    );
  }

  // Send message to server part................................................
  void sendMessage(String receiverId, String message, {List<String>? images}) {
    String trimmedMessage = message.trim();

    _webSocketService.sendMessage("message", {
      "receiverId": receiverId,
      "message": trimmedMessage,
      "files": images ?? [],
    });

    messageController.clear();
  }

  // Pick image from gallery part...............................................
  Future<void> selectImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (image != null) {
        selectedImagePath.value = image.path;
        debugPrint("Image selected: ${image.path}");
      }
    } catch (e) {
      debugPrint("Error selecting image: $e");
    }
  }


  // Send image to server part..................................................
  Future<void> uploadImage(String receiverId, String message) async {
    final ext = p.extension(selectedImagePath.value).toLowerCase();

    final mimeType = {
      '.jpg':  'jpeg',
      '.jpeg': 'jpeg',
      '.png':  'png',
      '.gif':  'gif',
      '.webp': 'webp',
    }[ext] ?? 'jpeg';


    if (selectedImagePath.value.isEmpty) return;

    try {
      final userData = await SharePref.getUserData();
      final String? token = userData?['token'];

      if (token == null || token.isEmpty) {
        if (kDebugMode) print("Token not found");
        return;
      }

      if (kDebugMode) print("Token being sent: $token");

      final baseUrl = Urls.baseUrlUploadImage.endsWith('/')
          ? Urls.baseUrlUploadImage.substring(0, Urls.baseUrlUploadImage.length - 1)
          : Urls.baseUrlUploadImage;

      var uri = Uri.parse('$baseUrl/chats/image-upload');
      if (kDebugMode) print("Upload URL: $uri");

      var request = http.MultipartRequest('POST', uri)
        ..headers['Authorization'] = token;

      var file = await http.MultipartFile.fromPath(
        'images',
        selectedImagePath.value,
        contentType: MediaType('image', mimeType),
      );
      request.files.add(file);

      var streamedResponse = await request.send();
      var responseBody = await streamedResponse.stream.bytesToString();

      if (kDebugMode) {
        print('Status: ${streamedResponse.statusCode}');
        print('Response: $responseBody');
      }

      if (streamedResponse.statusCode == 200) {
        var responseJson = jsonDecode(responseBody);
        var imageUrl = responseJson['data'][0];
        if (kDebugMode) print('Image URL: $imageUrl');

        sendMessage(receiverId, message, images: [imageUrl]);
        selectedImagePath.value = "";
      }
    } catch (e) {
      if (kDebugMode) print('Error uploading image: $e');
    }
  }

  // Track onLine/offLine status................................................
  String getLastSeenText(String userId) {
    _timerTick.value;
    final isOnline = onlineStatus[userId] ?? false;
    if (isOnline) return 'Online';

    final lastSeenStr = lastSeenMap[userId];
    if (lastSeenStr == null) return 'Offline';

    final lastSeenTime = DateTime.tryParse(lastSeenStr)?.toLocal();
    if (lastSeenTime == null) return 'Offline';

    final now = DateTime.now();
    final diff = now.difference(lastSeenTime);

    if (diff.inMinutes < 1) return 'Last seen just now';
    if (diff.inMinutes < 60) return 'Last seen ${diff.inMinutes} min ago';
    if (diff.inHours < 24) return 'Last seen ${diff.inHours} hour${diff.inHours > 1 ? 's' : ''} ago';
    return 'Last seen ${diff.inDays} day${diff.inDays > 1 ? 's' : ''} ago';
  }

  // Date and Time format.......................................................
  String _formatTime(String isoString) {
    try {
      final dateTime = DateTime.parse(isoString).toLocal();
      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '';
    }
  }

  @override
  void onClose() {
    _lastSeenTimer?.cancel();
    _webSocketService.close();
    super.onClose();
  }
}