import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter/material.dart';

class ToastHelper {
  static void show(
    String message, {
    ToastGravity gravity = ToastGravity.BOTTOM,
    bool isError = false,
    bool isSuccess = false,
  }) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: gravity,
      timeInSecForIosWeb: 2,
      backgroundColor: isError
          ? const Color(0xFFF56565)
          : isSuccess
          ? const Color(0xFF34D399)
          : const Color(0xFF1E2A3E),
      textColor: Colors.white,
      fontSize: 14.0,
    );
  }

  static void success(String message) => show(message, isSuccess: true);
  static void error(String message) => show(message, isError: true);
  static void info(String message) => show(message);
}
