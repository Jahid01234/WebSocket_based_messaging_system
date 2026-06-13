import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
    controller.fetchMessage(receiverId!);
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
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Get.back(),
                      child: const Icon(Icons.arrow_back),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          "Message",
                          style: globalTextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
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



