import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:websocket_based_messaging_system/core/const/app_colors.dart';

class ProfileController extends GetxController{


  void logoutTap(){
    Get.snackbar(
      "Logout Successful",
      "You have been logged out successfully",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.lightGreenColor,
      colorText: Colors.white,
      icon: Icon(Icons.check_circle, color: Colors.white),
      margin: EdgeInsets.all(16),
      borderRadius: 12,
      duration: Duration(seconds: 2),
    );
  }
}