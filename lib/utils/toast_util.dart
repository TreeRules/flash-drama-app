import 'package:flutter/material.dart';

import '../core/constants/app_keys.dart';

class ToastUtil {
  ToastUtil._();

  static void show(String message) {
    if (message.trim().isEmpty) {
      return;
    }
    final messenger = AppKeys.scaffoldMessengerKey.currentState;
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }
}
