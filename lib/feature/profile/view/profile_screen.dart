import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:websocket_based_messaging_system/core/const/app_colors.dart';
import 'package:websocket_based_messaging_system/core/const/app_size.dart';
import 'package:websocket_based_messaging_system/core/global_widgets/app_back_button.dart';
import 'package:websocket_based_messaging_system/core/style/global_text_style.dart';
import 'package:websocket_based_messaging_system/feature/profile/controller/profile_controller.dart';
import 'package:websocket_based_messaging_system/feature/profile/view/widgets/logout_bottom_sheet.dart';
import 'package:websocket_based_messaging_system/feature/profile/view/widgets/profile_component_tile.dart';

class ProfileScreen extends StatelessWidget {
  ProfileScreen({super.key});

  final ProfileController controller = Get.put(ProfileController());


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            SizedBox(height: getHeight(60)),
            AppBackButton(
              title: "Profile",
              showBackButton: Get.key.currentState!.canPop(),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(height: getHeight(60)),
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.account_circle_outlined,
                            size: 40,
                          ),
                          SizedBox(height: getHeight(10)),
                          Text(
                            "Md. Jahid Hasan",
                            style: globalTextStyle(
                                fontSize: 18,
                                color: AppColors.blackColor,
                                fontWeight: FontWeight.w500
                            ),
                          ),
                          Text(
                            "jahid@gmail.com",
                            style: globalTextStyle(
                                fontSize: 15,
                                color: AppColors.greyColor,
                                fontWeight: FontWeight.w500
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: getHeight(30)),
                    Divider(color: AppColors.greyColor.withValues(alpha: 0.3)),
                    SizedBox(height: getHeight(20)),
                    ProfileComponentTile(
                      icon: Icons.logout,
                      iconColor: Colors.red,
                      title: "Logout",
                      titleColor: Colors.red,
                      onTap: () {
                        logoutBottomSheet(context,controller);
                      },
                    ),
                    SizedBox(height: getHeight(30)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}