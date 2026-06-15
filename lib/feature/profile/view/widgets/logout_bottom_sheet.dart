import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:websocket_based_messaging_system/core/const/app_colors.dart';
import 'package:websocket_based_messaging_system/core/const/app_size.dart';
import 'package:websocket_based_messaging_system/core/global_widgets/app_primary_button.dart';
import 'package:websocket_based_messaging_system/core/style/global_text_style.dart';
import 'package:websocket_based_messaging_system/feature/profile/controller/profile_controller.dart';

void logoutBottomSheet(BuildContext context, ProfileController controller) {
  showModalBottomSheet(
    backgroundColor: Colors.white,
    context: context,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(20),
      ),
    ),
    builder: (context) {
      return Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: getHeight(20)),
            Text(
              "Logout",
              style: globalTextStyle(
                fontSize: 20,
                color: AppColors.blackColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: getHeight(10)),
            Text(
              "Are you sure you want to logout?",
              textAlign: TextAlign.center,
              style: globalTextStyle(
                  fontSize: 16,
                  color: AppColors.greyColor,
                  fontWeight: FontWeight.w400
              ),
            ),
            SizedBox(height: getHeight(30)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AppPrimaryButton(
                  height: 50,
                  width: 130,
                  text: "Cancel",
                  textColor: AppColors.blackColor,
                  bgColor: AppColors.greyColor.withValues(alpha: 0.3),
                  onTap: () {
                    Get.back();
                  },
                ),
                AppPrimaryButton(
                  height: 50,
                  width: 130,
                  text: "Logout",
                  textColor: AppColors.whiteColor,
                  onTap: () {
                    Get.back();
                    //controller.logoutTap();
                  },
                ),
              ],
            ),
            SizedBox(height: getHeight(20)),
          ],
        ),
      );
    },
  );
}