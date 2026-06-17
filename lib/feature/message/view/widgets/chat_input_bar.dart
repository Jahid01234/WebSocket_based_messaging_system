import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:websocket_based_messaging_system/core/style/global_text_style.dart';
import 'package:websocket_based_messaging_system/feature/message/controller/message_controller.dart';

class ChatInputBar extends StatelessWidget {
  final String? receiverId;
  ChatInputBar({
    super.key,
    this.receiverId,
  });

  final MessageController controller = Get.find<MessageController>();

  @override
  Widget build(BuildContext context) {
    return Obx(
          () => Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(35),
          color: Colors.grey.shade200,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        child: Row(
          children: [
            // Image or Attach Icon
            controller.selectedImagePath.value.isNotEmpty
                ? Stack(
              alignment: Alignment.topRight,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(controller.selectedImagePath.value),
                    height: 40,
                    width: 40,
                    fit: BoxFit.cover,
                  ),
                ),
                GestureDetector(
                  onTap: () => controller.selectedImagePath.value = '',
                  child: const CircleAvatar(
                    radius: 8,
                    backgroundColor: Colors.red,
                    child: Icon(
                      Icons.close,
                      size: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            )
                : GestureDetector(
              onTap: () => controller.selectImage(),
              child: Icon(Icons.image, size: 24),
            ),

            const SizedBox(width: 12),

            // Message Text Field
            Expanded(
              child: TextField(
                controller: controller.messageController,
                decoration: InputDecoration.collapsed(
                  fillColor: Colors.grey,
                  hintText: "Type message...",
                  hintStyle: globalTextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                    color: Colors.black.withAlpha(180),
                  ),
                ),
                onEditingComplete: () async {
                  final text = controller.messageController.text.trim();
                  if (text.isNotEmpty ||
                      controller.selectedImagePath.value.isNotEmpty) {
                    if (controller.selectedImagePath.value.isNotEmpty) {
                      await controller.uploadImage(receiverId!, text);
                    } else {
                      controller.sendMessage(receiverId!, text);
                    }
                    FocusScope.of(context).unfocus();
                  }
                },
              ),
            ),

            GestureDetector(
              onTap: () async {
                final text = controller.messageController.text.trim();
                if (text.isNotEmpty ||
                    controller.selectedImagePath.value.isNotEmpty) {
                  if (controller.selectedImagePath.value.isNotEmpty) {
                    await controller.uploadImage(receiverId!, text);
                  } else {
                    controller.sendMessage(receiverId!, text);
                  }
                  FocusScope.of(context).unfocus();
                }
              },
              child: Icon(Icons.send, color: Colors.black.withAlpha(180)),
            ),
          ],
        ),
      ),
    );
  }
}