import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:websocket_based_messaging_system/feature/message/view/message_screen.dart';
import 'package:websocket_based_messaging_system/feature/profile/view/profile_screen.dart';

class BottomNavBarController extends GetxController{
  var selectedIndex = 0.obs;
  final List<Map<String, dynamic>> navItems = [
    {
      'icon': Icons.message,
      'title': 'Message',
    },
    {
      'icon': Icons.person,
      'title': 'Profile',
    },
  ];

  void changeIndex(int index) {
    selectedIndex.value = index;
  }

  final List<Widget> pages = [
    MessageScreen(),
    ProfileScreen()
  ];
}