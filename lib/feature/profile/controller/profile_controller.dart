import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:websocket_based_messaging_system/core/const/app_colors.dart';
import 'package:websocket_based_messaging_system/core/service_class/local_service/shared_preferences_helper.dart';

class ProfileController extends GetxController{

  var name = ''.obs;
  var email = ''.obs;
  var userId = ''.obs;
  var token = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadUser();
  }

  Future<void> loadUser() async {
    final userData = await SharePref.getUserData();

    print("USER DATA: $userData");

    if (userData != null) {
      name.value =
          userData['name'] ??
              userData['fullName'] ??
              userData['userName'] ??
              'Unknown User';

      email.value =
          userData['email'] ??
              userData['emailAddress'] ??
              'No Email';
    }
  }

  Future<void> logout() async {
    await SharePref.clearAll();
    Get.offAllNamed('/login');
  }
}