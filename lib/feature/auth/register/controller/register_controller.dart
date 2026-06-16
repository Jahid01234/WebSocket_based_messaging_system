import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:websocket_based_messaging_system/core/network_caller/end_points.dart';
import 'package:websocket_based_messaging_system/core/routes/app_routes.dart';

class RegisterController extends GetxController{
  final TextEditingController userNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  RxBool isPasswordHidden = true.obs;
  RxBool isChecked = false.obs;
  RxBool isLoading = false.obs;

  RxString? userNameError = ''.obs;
  RxString? emailError = ''.obs;
  RxString? passwordError = ''.obs;
  RxString? termConditionError = ''.obs;

  void toggleCheck() {
    isChecked.value = !isChecked.value;
    validTermCondition();
  }

  void togglePasswordVisibility() {
    isPasswordHidden.value = !isPasswordHidden.value;
  }


  void validateUserName(String value) {
    if (value.isEmpty) {
      userNameError!.value = "Username required";
    } else if (value.length < 3) {
      userNameError!.value = "Username must be at least 3 characters";
    } else {
      userNameError!.value = '';
    }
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

  void validTermCondition() {
    if (!isChecked.value) {
      termConditionError!.value =
      "Please accept the Privacy Policy and Terms of Use";
    } else {
      termConditionError!.value = '';
    }
  }

  // Registration method call.....................................................
  Future<void> createAccount() async {
    validateUserName(userNameController.text);
    validateEmail(emailController.text);
    validatePassword(passwordController.text);
    validTermCondition();

    if (userNameError!.value.isEmpty &&
        emailError!.value.isEmpty &&
        passwordError!.value.isEmpty &&
        termConditionError!.value.isEmpty) {
      isLoading.value = true;

      try {
        String url = Urls.register;
        final response = await http.post(
          Uri.parse(url),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'fullName': userNameController.text.trim(),
            'email': emailController.text.trim(),
            'password': passwordController.text.trim(),
          }),
        );

        log("Registration Response Urls: $url");
        log("Registration Response status code: ${response.statusCode}");
        log("Registration Response body: ${response.body}");

        final body = jsonDecode(response.body);
        if (response.statusCode == 201 && body['success'] == true) {
          EasyLoading.showSuccess("Registration is successful.");
          clearForm();
          Get.toNamed(AppRoutes.login);
        } else {
          EasyLoading.showError(body['message'] ?? 'Registration failed');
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
    userNameController.clear();
    emailController.clear();
    passwordController.clear();
  }

  @override
  void dispose() {
    userNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}