import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:http/http.dart' as http;
import 'package:websocket_based_messaging_system/core/network_caller/end_points.dart';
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

  // Login method call..........................................................
  Future<void> loginAccount() async {
    validateEmail(emailController.text);
    validatePassword(passwordController.text);

    if (emailError!.value.isEmpty && passwordError!.value.isEmpty) {
      isLoading.value = true;

      try {
        String url = Urls.login;
        final response = await http.post(
          Uri.parse(url),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'email': emailController.text.trim(),
            'password': passwordController.text.trim(),
          }),
        );

        log("Login Response Urls: $url");
        log("Login Response status code: ${response.statusCode}");
        log("Login Response body: ${response.body}");

        final body = jsonDecode(response.body);
        if (response.statusCode == 200 && body['success'] == true) {
          final data = body['data'];
          await SharePref.storeUserData({
            'fullName': data['user']['fullName'],
            'email': data['user']['email'],
            'id': data['user']['id'],
            'token': data['token'],
          });

          clearForm();
          Get.offNamed(AppRoutes.bottomNavBar);
        } else {
          EasyLoading.showError(body['message'] ?? 'Login failed');
        }
      } on SocketException {
        log("No Internet connection");
        EasyLoading.showError(
          "No Internet connection. Please check your network.",
        );
      } on TimeoutException {
        log("Request timed out");
        EasyLoading.showError(
          "Server is taking too long to respond. Please try again later.",
        );
      } on HttpException {
        log("HTTP Exception occurred");
        EasyLoading.showError("Something went wrong. Please try again.");
      } on FormatException {
        log("Invalid JSON format");
        EasyLoading.showError("Server response was not in the expected format.");
      } catch (e) {
        EasyLoading.showError('Unable to connect to the server. Please try again later.');
        if (kDebugMode) {
          print("Error: $e");
        }
      } finally {
        isLoading.value = false;
        EasyLoading.dismiss();
      }
    } else {
      EasyLoading.showError("Please fix the errors");
    }
  }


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