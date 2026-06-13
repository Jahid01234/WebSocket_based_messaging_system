import 'package:flutter/material.dart';
import 'package:websocket_based_messaging_system/core/const/app_colors.dart';
import 'package:websocket_based_messaging_system/core/style/global_text_style.dart';

class CustomFieldTitle extends StatelessWidget {
  final String title;

  const CustomFieldTitle({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: globalTextStyle(
          fontSize: 16,
          color: AppColors.blackColor,
          fontWeight: FontWeight.w500
      ),
    );
  }
}