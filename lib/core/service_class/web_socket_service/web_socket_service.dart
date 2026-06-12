import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class WebSocketService {
  WebSocketChannel? channel;
  Function(Map<String, dynamic>)? onMessageReceived;

  /// Connects to the WebSocket server using the provided URL and token
  void connect(String url, String token) {
    try {
      channel = WebSocketChannel.connect(Uri.parse(url));
      _authenticate(token);

      channel!.stream.listen(
            (message) {
          _handleMessage(message);
        },
        onDone: () {
          if (kDebugMode) print("WebSocket connection closed.");
        },
        onError: (error) {
          if (kDebugMode) print("WebSocket error: $error");
        },
      );
    } catch (e) {
      if (kDebugMode) print("WebSocket connection failed: $e");
    }
  }

  /// Sends the authentication message to the server
  void _authenticate(String token) {
    final authMessage = jsonEncode({"event": "authenticate", "token": token});
    channel?.sink.add(authMessage);

    if (kDebugMode) {
      print("Sent authentication message: $authMessage");
    }
  }

  /// Handles all incoming messages from the server
  void _handleMessage(String message) {
    try {
      final decoded = jsonDecode(message);
      if (decoded is Map<String, dynamic>) {
        if (kDebugMode) {
          print("Received WebSocket message: $decoded");
        }

        if (decoded['event'] == 'MESSAGE_LIST') {
          if (kDebugMode) {
            print("Received MESSAGE_LIST data: ${decoded['data']}");
          }
        }

        onMessageReceived?.call(decoded);
      }
    } catch (e) {
      if (kDebugMode) print("Error decoding WebSocket message: $e");
    }
  }

  /// Sends a message to the WebSocket server
  void sendMessage(String event, [Map<String, dynamic>? data]) {
    if (channel == null) {
      if (kDebugMode) print("WebSocket channel is not connected.");
      return;
    }

    final message = {
      "event": event,
      ...?data, // merge only if data is not null
    };

    final encoded = jsonEncode(message);
    channel!.sink.add(encoded);

    if (kDebugMode) {
      print("Sent WebSocket message: $encoded");
    }
  }

  /// Closes the WebSocket connection safely
  void close() {
    if (channel != null) {
      if (kDebugMode) print("Closing WebSocket connection.");
      channel!.sink.close();
      channel = null;
    } else {
      if (kDebugMode) print("WebSocket channel already closed.");
    }
  }

  /// Exposes the message stream (used for manual listening if needed)
  Stream get messages {
    if (channel == null) {
      if (kDebugMode) print("WebSocket channel is not connected.");
      return Stream.empty();
    }
    return channel!.stream;
  }
}