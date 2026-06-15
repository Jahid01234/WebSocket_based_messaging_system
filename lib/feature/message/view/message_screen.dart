import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:websocket_based_messaging_system/core/style/global_text_style.dart';
import 'package:websocket_based_messaging_system/feature/message/controller/message_controller.dart';
import 'package:websocket_based_messaging_system/feature/message/view/chat_screen.dart';


class MessageScreen extends StatelessWidget {
  MessageScreen({super.key});

  final MessageController messageController = Get.put(MessageController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        decoration: BoxDecoration(),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 15),
              Text(
                "User List",
                style: globalTextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Obx(() {
                  if (messageController.messagesList.isEmpty) {
                    return Center(
                      child: Text(
                        "No Messages",
                        style: globalTextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey,
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.only(
                      left: 20,
                      right: 20,
                      bottom: 75,
                    ),
                    itemCount: messageController.messagesList.length,
                    itemBuilder: (context, index) {
                      final msg = messageController.messagesList[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: InkWell(
                          onTap: () {
                            Get.to(
                                  () => ChatScreen(
                                receiverId: msg['receiverId'] ?? '',
                                receiverName: msg['name'] ?? '',
                                receiverImage: msg['image'] ?? '',
                              ),
                            );
                          },
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 25,
                                backgroundImage:
                                (msg['image'] != null &&
                                    msg['image'].toString().isNotEmpty)
                                    ? NetworkImage(msg['image'])
                                    : const AssetImage(
                                  "assets/images/dog1.png",
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      msg['name'].isEmpty
                                          ? "Unknown"
                                          : msg['name'] ?? "",
                                      style: globalTextStyle(
                                        fontWeight: FontWeight.w400,
                                        fontSize: 14,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      msg['message'] ?? '',
                                      overflow: TextOverflow.ellipsis,
                                      style: globalTextStyle(
                                        fontWeight: FontWeight.w400,
                                        fontSize: 14,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    msg['date'] ?? '',
                                    style: globalTextStyle(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 11,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    msg['time'] ?? '',
                                    style: globalTextStyle(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 11,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}