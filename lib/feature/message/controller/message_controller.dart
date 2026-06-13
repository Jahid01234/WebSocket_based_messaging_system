import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:websocket_based_messaging_system/core/service_class/web_socket_service/web_socket_service.dart';
import 'package:websocket_based_messaging_system/feature/message/model/message_model.dart';


class MessageController extends GetxController {
  var conversations = <ChatConversation>[].obs;
  var messages = <String, List<Message>>{}.obs;
  var isLoading = false.obs;

  final WebSocketService _webSocketService = WebSocketService();
  var selectedImagePath = "".obs;
  String currentUserId = '';
  String currentUserName = '';
  String currentUserProfileImage = '';
  // final ImagePicker _imagePicker = ImagePicker();
  final RxList<ChatMessage> chatMessages = <ChatMessage>[].obs;
  final RxList<Map<String, dynamic>> messagesList =
      <Map<String, dynamic>>[].obs;

  TextEditingController messageController = TextEditingController();

  // UserProfileController userProfileController = Get.put(
  //   UserProfileController(),
  // );

  @override
  void onInit() async {
    super.onInit();
    debugPrint("currentUserId: $currentUserId");

    authentication();
  }

  Future<void> authentication() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var token = prefs.getString('token') ?? '';

    currentUserId = prefs.getString('userId') ?? '';

    currentUserName = prefs.getString('userName') ?? 'Me';
    currentUserProfileImage = prefs.getString('userProfileImage') ?? '';

    if (kDebugMode) {
      print("Token: $token");
      print("Current User ID: $currentUserId");
    }

    //_webSocketService.connect('wss://jm9ffg7n-5005.inc1.devtunnels.ms/', token);
    _webSocketService.connect('wss://echo.websocket.org', token);
    _webSocketService.sendMessage("messageList");

    _webSocketService.onMessageReceived = (message) {
      if (kDebugMode) {
        print("Received socket message in controller: $message");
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
              userName: isMe ? currentUserName : 'User',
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
  }

  void fetchMessage(String receiverId) {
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

  void sendMessage(String receiverId, String message, {List<String>? images}) {
    String trimmedMessage = message.trim();

    _webSocketService.sendMessage("message", {
      "receiverId": receiverId,
      "message": trimmedMessage,
      "files": images ?? [],
    });

    messageController.clear();
  }

  // Future<void> selectImage() async {
  //   try {
  //     final XFile? image = await _imagePicker.pickImage(
  //       source: ImageSource.gallery,
  //     );
  //     if (image != null) {
  //       selectedImagePath.value = image.path;
  //       debugPrint("Image selected: ${image.path}");
  //     }
  //   } catch (e) {
  //     debugPrint("Error selecting image: $e");
  //   }
  // }

  // Future<void> uploadImage(String receiverId, String message) async {
  //   if (selectedImagePath.value.isEmpty) return;
  //
  //   try {
  //     SharedPreferences prefs = await SharedPreferences.getInstance();
  //     String? token = prefs.getString('token');
  //     if (token == null) {
  //       if (kDebugMode) {
  //         print("Token not found");
  //       }
  //       return;
  //     }
  //
  //     var uri = Uri.parse('${Urls.baseUrl}/chats/image-upload');
  //     var request = http.MultipartRequest('POST', uri)
  //       ..headers['Authorization'] = token;
  //
  //     // Attach the selected image
  //     var file = await http.MultipartFile.fromPath(
  //       'images',
  //       selectedImagePath.value,
  //     );
  //     request.files.add(file);
  //
  //     var response = await request.send();
  //     if (response.statusCode == 200) {
  //       var responseBody = await response.stream.bytesToString();
  //       var responseJson = jsonDecode(responseBody);
  //
  //       var imageUrl = responseJson['data'][0];
  //       if (kDebugMode) {
  //         print('Image URL: $imageUrl');
  //       }
  //
  //       sendMessage(receiverId, message, images: [imageUrl]);
  //
  //       selectedImagePath.value = "";
  //     } else {
  //       if (kDebugMode) {
  //         print('Failed to upload image: ${response.statusCode}');
  //       }
  //     }
  //   } catch (e) {
  //     if (kDebugMode) {
  //       print('Error uploading image: $e');
  //     }
  //   }
  // }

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
    _webSocketService.close();
    super.onClose();
  }
}