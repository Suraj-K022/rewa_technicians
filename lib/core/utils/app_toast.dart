import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'app_logger.dart';

class AppToast {
  static Future<void> success(String message) => _show(
        message,
        backgroundColor: const Color(0xFF16A34A),
      );

  static Future<void> error(String message) => _show(
        message,
        backgroundColor: const Color(0xFFDC2626),
      );

  static Future<void> info(String message) => _show(
        message,
        backgroundColor: const Color(0xFF1E293B),
      );

  static Future<void> _show(
    String message, {
    required Color backgroundColor,
  }) async {
    try {
      await Fluttertoast.cancel();
      await Fluttertoast.showToast(
        msg: message,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: backgroundColor,
        textColor: Colors.white,
        fontSize: 14,
      );
    } catch (e) {
      AppLogger.w('Toast skipped (rebuild app if plugin was just added): $e');
    }
  }
}
