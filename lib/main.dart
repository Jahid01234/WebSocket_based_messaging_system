import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:websocket_based_messaging_system/app.dart';
import 'package:websocket_based_messaging_system/core/const/app_fonts.dart';
import 'package:websocket_based_messaging_system/core/service_class/local_service/shared_preferences_helper.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await AppFonts.loadGoogleFonts();
  _configEasyLoading();
  final userData = await SharePref.getUserData();
  final bool isLoggedIn = userData != null &&
      (userData['token'] ?? '').toString().isNotEmpty;

  runApp(MyApp(isLoggedIn: isLoggedIn));
}

void _configEasyLoading() {
  EasyLoading.instance
    ..indicatorType = EasyLoadingIndicatorType.fadingCircle
    ..loadingStyle = EasyLoadingStyle.custom
    ..backgroundColor = Colors.white
    ..indicatorColor = Colors.green
    ..textColor = Colors.black
    ..maskType = EasyLoadingMaskType.black
    ..userInteractions = false
    ..dismissOnTap = false;
}



