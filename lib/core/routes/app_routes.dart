import 'package:get/get.dart';
import 'package:websocket_based_messaging_system/feature/auth/login/view/login_screen.dart';
import 'package:websocket_based_messaging_system/feature/auth/register/view/register_screen.dart';
import 'package:websocket_based_messaging_system/feature/bottom_nav/view/bottom_nav_screen.dart';

class AppRoutes {
  // Get routes name here.......
  static const String login = '/login';
  static const String register = '/register';
  static const String bottomNavBar = '/bottomNavBar';


  // Get routes here.......
  static List<GetPage> routes = [
    GetPage(
      name: login,
      page: () => LoginScreen(),
      transition: Transition.leftToRight,
    ),
    GetPage(
      name: register,
      page: () => RegisterScreen(),
      transition: Transition.leftToRight,
    ),
    GetPage(
      name: bottomNavBar,
      page: () => BottomNavBarScreen(),
      transition: Transition.leftToRight,
    ),
  ];

}