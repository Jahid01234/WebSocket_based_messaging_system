import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BottomNavBarController extends GetxController{
  var selectedIndex = 0.obs;
  final List<Map<String, dynamic>> navItems = [
    {
      'icon': Icons.home,
      'title': 'Home',
    },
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

    // HomeScreen(),
    // MessageScreen(),
    // ProfileScreen()
  ];
}