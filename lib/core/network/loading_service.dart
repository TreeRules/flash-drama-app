import 'package:flutter/material.dart';

import '../constants/app_keys.dart';
import '../constants/app_theme.dart';

class LoadingService {
  LoadingService._();

  static int _count = 0;
  static bool _visible = false;

  static void show() {
    _count++;
    if (_visible) {
      return;
    }
    final context = AppKeys.navigatorKey.currentContext;
    if (context == null) {
      return;
    }
    _visible = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
          child: Padding(
            padding: EdgeInsets.all(22),
            child: CircularProgressIndicator(color: AppTheme.primary),
          ),
        ),
      ),
    );
  }

  static void hide() {
    if (_count > 0) {
      _count--;
    }
    if (_count != 0 || !_visible) {
      return;
    }
    final navigator = AppKeys.navigatorKey.currentState;
    if (navigator != null && navigator.canPop()) {
      navigator.pop();
    }
    _visible = false;
  }

  static void forceHide() {
    _count = 0;
    hide();
  }
}
