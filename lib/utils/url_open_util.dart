import 'package:flutter/services.dart';

import '../core/constants/app_constants.dart';

class UrlOpenUtil {
  UrlOpenUtil._();

  static const MethodChannel _channel = MethodChannel(
    'flash_drama/url_launcher',
  );

  static Future<bool> open(String url) async {
    final trimmed = _normalizeUrl(url);
    if (trimmed.isEmpty) {
      return false;
    }
    try {
      return await _channel.invokeMethod<bool>('openUrl', {'url': trimmed}) ??
          false;
    } catch (_) {
      return false;
    }
  }

  static String _normalizeUrl(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) {
      return '';
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null) {
      return trimmed;
    }
    if (uri.hasScheme) {
      return trimmed;
    }
    if (trimmed.startsWith('www.')) {
      return 'https://$trimmed';
    }
    return AppConstants.resolveResourceUrl(trimmed);
  }
}
