import 'package:flutter/material.dart';
import 'package:websocket_based_messaging_system/core/style/global_text_style.dart';
import 'package:websocket_based_messaging_system/feature/message/model/message_model.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;

  const ChatBubble({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final isMe = message.isMe;
    final bgColor = const Color(0xFF51AFE5).withAlpha(300);
    final radius = isMe
        ? const BorderRadius.only(
      topLeft: Radius.circular(24),
      bottomRight: Radius.circular(24),
      bottomLeft: Radius.circular(24),
    )
        : const BorderRadius.only(
      topRight: Radius.circular(24),
      bottomRight: Radius.circular(24),
      bottomLeft: Radius.circular(24),
    );

    return Row(
      mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!isMe)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            height: 46,
            width: 46,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                message.profileUrl.isEmpty
                    ? 'https://upload.wikimedia.org/wikipedia/commons/7/7c/Profile_avatar_placeholder_large.png'
                    : message.profileUrl,
                fit: BoxFit.cover,
              ),
            ),
          ),
        if (!isMe) const SizedBox(width: 8),
        Flexible(
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: bgColor, borderRadius: radius),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      message.userName,
                      style: globalTextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      message.time,
                      style: globalTextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                if (message.text != null)
                  Text(
                    message.text!,
                    style: globalTextStyle(
                      fontWeight: FontWeight.w400,
                      fontSize: 14,
                      color: Colors.black.withAlpha(150),
                    ),
                  ),
                if (message.imageUrl != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(message.imageUrl!),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (isMe) const SizedBox(width: 8),
        if (isMe)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            height: 46,
            width: 46,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                message.profileUrl.isEmpty
                    ? 'https://upload.wikimedia.org/wikipedia/commons/7/7c/Profile_avatar_placeholder_large.png'
                    : message.profileUrl,
                fit: BoxFit.cover,
              ),
            ),
          ),
      ],
    );
  }
}