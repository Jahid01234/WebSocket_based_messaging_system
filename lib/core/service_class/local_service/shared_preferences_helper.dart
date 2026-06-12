import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';


class SharePref {
  static const String _userDataKey = 'user-data';
  static const String _rememberMeKey = 'remember-me';
  static const String _emailKey = 'email';
  static const String _nameKey = 'name';
  static const String _passwordKey = 'password';
  static const String _tokenKey = 'token';
  static const String _idKey = 'id';
  static const String _fcmTokenKey = 'fcm-token';
  static const String _subcriptionKey = 'subcription';
  static const String _roleKey = 'role';
  static const String _uid = 'uid';
  static const String _accessGroupKey = 'accessGroup';

  static bool rememberMe = false;
  static String? savedEmail;
  static String? savedName;
  // static String? savedPassword;
  static String? token;

  static Future<void> saveFcmToken(String token) async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    await sharedPreferences.setString(_fcmTokenKey, token);
  }

  // Method to get FCM token
  static Future<String?> getFcmToken() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    return sharedPreferences.getString(_fcmTokenKey);
  }

  static Future<void> storeUserData(Map<String, dynamic> userData) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Save userData as JSON string
    String userDataString = json.encode(userData);
    await prefs.setString('userData', userDataString);

    if (kDebugMode) {
      print("UserData Stored: $userDataString");
    } // Add this line to verify data
  }

  static Future<Map<String, dynamic>?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    String? userDataString = prefs.getString('userData');

    if (userDataString != null) {
      try {
        // Decode the JSON string into a map
        return Map<String, dynamic>.from(json.decode(userDataString));
      } catch (e) {
        if (kDebugMode) {
          print("Error decoding userData: $e");
        }
      }
    }
    return null;
  }

  // Get saved email
  static Future<String?> getSavedEmail() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    return sharedPreferences.getString(_emailKey);
  }

  static Future<String?> getSavedName() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    return sharedPreferences.getString(_nameKey); // Retrieve the name
  }

  static Future<void> saveToken(String token) async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    await sharedPreferences.setString(_tokenKey, token);
  }

  // Get saved token
  static Future<String?> getSavedToken() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    return sharedPreferences.getString(_tokenKey); // Retrieve token
  }

  static Future<void> saveAccessGroup(List<String> accessGroup) async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    await sharedPreferences.setStringList(_accessGroupKey, accessGroup);
  }

  // Retrieve saved access group as a list of strings
  static Future<List<String>?> getAccessGroup() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    return sharedPreferences.getStringList(_accessGroupKey); // Retrieve list
  }

  static Future<void> saveSubcription(bool subscription) async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    await sharedPreferences.setBool(_subcriptionKey, subscription);
  }

  static Future<bool?> getSavedSubcription() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    return sharedPreferences.getBool(_subcriptionKey); // Retrieve subscription
  }

  static Future<void> saveRole(String role) async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    await sharedPreferences.setString(_roleKey, role);
    if (kDebugMode) {
      print("Role saved: $role");
    } // Add this to verify the role is saved
  }

  static Future<String?> getSavedRole() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    String? role = sharedPreferences.getString(_roleKey);
    if (kDebugMode) {
      print("Fetched role: $role");
    } // Add this to verify the fetched role
    return role;
  }

  static Future<void> saveUserId(String id) async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    await sharedPreferences.setString(_idKey, id);
  }

  static Future<String?> getSavedUserId() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    return sharedPreferences.getString(_idKey);
  }

  // Method to clear all saved preferences (clearAll)
  static Future<void> clearAll() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    await sharedPreferences.remove(_userDataKey);
    await sharedPreferences.remove(_rememberMeKey);
    await sharedPreferences.remove(_emailKey);
    await sharedPreferences.remove(_passwordKey);
    await sharedPreferences.remove(_tokenKey);
    await sharedPreferences.remove(_fcmTokenKey);
    await sharedPreferences.remove(_subcriptionKey);
    await sharedPreferences.remove(_roleKey);
    await sharedPreferences.remove(_uid);
    await sharedPreferences.remove(_idKey);
  }
}