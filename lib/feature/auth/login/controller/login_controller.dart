import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:websocket_based_messaging_system/core/routes/app_routes.dart';
import 'package:websocket_based_messaging_system/core/service_class/local_service/shared_preferences_helper.dart';

class LoginController extends GetxController{
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  RxBool isPasswordHidden = true.obs;
  RxBool isLoading = false.obs;

  RxString? emailError = ''.obs;
  RxString? passwordError = ''.obs;

  void togglePasswordVisibility() {
    isPasswordHidden.value = !isPasswordHidden.value;
  }


  void validateEmail(String value) {
    if (value.isEmpty) {
      emailError!.value = "Email required";
    } else if (!GetUtils.isEmail(value)) {
      emailError!.value = "Invalid email";
    } else {
      emailError!.value = '';
    }
  }

  void validatePassword(String value) {
    if (value.isEmpty) {
      passwordError!.value = "Password required";
    } else if (value.length < 8) {
      passwordError!.value = "Minimum 8 characters";
    } else {
      passwordError!.value = '';
    }
  }


  Future<void> loginAccount() async {
    validateEmail(emailController.text);
    validatePassword(passwordController.text);

    if (emailError!.value.isEmpty && passwordError!.value.isEmpty) {
      isLoading.value = true;

      try {
        final response = await http.post(
          Uri.parse('http://10.11.65.121:5005/api/auth/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'email': emailController.text.trim(),
            'password': passwordController.text.trim(),
          }),
        );

        final body = jsonDecode(response.body);

        if (response.statusCode == 200 && body['success'] == true) {
          final data = body['data'];

          // token, userId, name সেভ করো — websocket এর জন্য লাগবে
          await SharePref.saveToken(data['token']);
          await SharePref.saveUserId(data['user']['id']);

          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('userId', data['user']['id']);
          await prefs.setString('userName', data['user']['fullName']);

          clearForm();
          Get.offNamed(AppRoutes.bottomNavBar);
        } else {
          EasyLoading.showError(body['message'] ?? 'Login failed');
        }
      } catch (e) {
        EasyLoading.showError('Server এর সাথে সংযোগ করা যায়নি');
        debugPrint('Login error: $e');
      } finally {
        isLoading.value = false;
      }
    } else {
      EasyLoading.showError("Please fix the errors");
    }
  }

  // Future<void> loginAccount() async {
  //   validateEmail(emailController.text);
  //   validatePassword(passwordController.text);
  //
  //   if (emailError!.value.isEmpty && passwordError!.value.isEmpty) {
  //     isLoading.value = true;
  //
  //     try {
  //       final response = await http.post(
  //         Uri.parse('http://10.11.65.121:5005/api/auth/login'),
  //         headers: {'Content-Type': 'application/json'},
  //         body: jsonEncode({
  //           'email': emailController.text.trim(),
  //           'password': passwordController.text.trim(),
  //         }),
  //       );
  //
  //       final body = jsonDecode(response.body);
  //
  //       if (response.statusCode == 200 && body['success'] == true) {
  //         final data = body['data'];
  //         final user = data['user'];
  //
  //         // 🔥 TOKEN
  //         await SharePref.saveToken(data['token']);
  //
  //         // 🔥 USER DATA (IMPORTANT FIX)
  //         await SharePref.storeUserData({
  //           "id": user['id'],
  //           "name": user['fullName'],
  //           "email": user['email'] ?? '',
  //         });
  //
  //         // 🔥 OPTIONAL (remove if not needed)
  //         await SharePref.saveUserId(user['id']);
  //
  //         clearForm();
  //         Get.offNamed(AppRoutes.bottomNavBar);
  //       } else {
  //         EasyLoading.showError(body['message'] ?? 'Login failed');
  //       }
  //     } catch (e) {
  //       EasyLoading.showError('Server এর সাথে সংযোগ করা যায়নি');
  //       debugPrint('Login error: $e');
  //     } finally {
  //       isLoading.value = false;
  //     }
  //   } else {
  //     EasyLoading.showError("Please fix the errors");
  //   }
  // }

  void clearForm(){
    emailController.clear();
    passwordController.clear();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}