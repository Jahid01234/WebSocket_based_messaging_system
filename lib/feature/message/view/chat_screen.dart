import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:websocket_based_messaging_system/core/const/app_size.dart';
import 'package:websocket_based_messaging_system/core/style/global_text_style.dart';
import 'package:websocket_based_messaging_system/feature/message/controller/message_controller.dart';
import 'package:websocket_based_messaging_system/feature/message/view/widgets/chat_bubble.dart';
import 'package:websocket_based_messaging_system/feature/message/view/widgets/chat_input_bar.dart';


class ChatScreen extends StatelessWidget {
  final String? receiverId;
  final String? receiverName;
  final String? receiverImage;

  ChatScreen({
    super.key,
    this.receiverId,
    this.receiverName,
    this.receiverImage,
  });

  final MessageController controller = Get.put(MessageController());
  final ScrollController _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    controller.fetchMessage(receiverId!,receiverName!);
    debugPrint("Receiver ID: $receiverId");

    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Container(
          decoration: BoxDecoration(),
          child: SafeArea(
            child: Column(
              children: [
                SizedBox(height: getHeight(20)),
                Obx(() {
                  final isOnline = controller.onlineStatus[receiverId] ?? false;
                  String getLastSeenText(String userId) {
                    final isOnline = controller.onlineStatus[userId] ?? false;
                    if (isOnline) return 'Online';

                    final lastSeenStr = controller.lastSeenMap[userId];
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

                  return Row(
                    children: [
                      GestureDetector(
                        onTap: () => Get.back(),
                        child: const Icon(Icons.arrow_back),
                      ),
                      const SizedBox(width: 12),
                      CircleAvatar(
                        radius: 20,
                        backgroundImage: (receiverImage != null && receiverImage!.isNotEmpty)
                            ? NetworkImage(receiverImage!)
                            : const NetworkImage(
                          'https://upload.wikimedia.org/wikipedia/commons/7/7c/Profile_avatar_placeholder_large.png',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              receiverName ?? 'User',
                              style: globalTextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            Row(
                              children: [
                                Container(
                                  height: 8,
                                  width: 8,
                                  decoration: BoxDecoration(
                                    color: isOnline ? Colors.green : Colors.grey,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  getLastSeenText(receiverId!),
                                  style: globalTextStyle(
                                    fontSize: 12,
                                    color: isOnline ? Colors.green : Colors.grey,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }),
                const SizedBox(height: 20),
                Expanded(
                  child: Obx(() {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (_scrollController.hasClients) {
                        final position =
                            _scrollController.position.maxScrollExtent;
                        if (_scrollController.position.pixels != position) {
                          _scrollController.jumpTo(position);
                        }
                      }
                    });

                    final messages = controller.chatMessages;
                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final msg = messages[index];
                        if (kDebugMode) {
                          print(msg.userName);
                        }
                        return Align(
                          alignment: msg.isMe
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Tooltip(
                            message: "${"Sent_at"} ${msg.time}",
                            child: ChatBubble(message: msg),
                          ),
                        );
                      },
                    );
                  }),
                ),
                const SizedBox(height: 20),
                ChatInputBar(receiverId: receiverId!),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}



