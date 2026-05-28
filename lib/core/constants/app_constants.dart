class AppConstants {
  AppConstants._();

  static const int successCode = 200;
  static const int unauthorizedCode = 401;
  static const String tokenKey = 'flash_drama_token';
  static const String tokenNameKey = 'flash_drama_token_name';
  static const String tokenPrefixKey = 'flash_drama_token_prefix';
  static const String userKey = 'flash_drama_user';

  static String get apiBaseUrl {
    const defined = String.fromEnvironment('API_BASE_URL');
    if (defined.isNotEmpty) {
      return defined;
    }
    return 'http://192.168.2.119:8080';
  }

  static String resolveResourceUrl(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) {
      return '';
    }

    final baseUri = Uri.tryParse(apiBaseUrl);
    final uri = Uri.tryParse(trimmed);
    if (baseUri == null || uri == null) {
      return trimmed;
    }

    if (!uri.hasScheme) {
      return baseUri.resolve(trimmed).toString();
    }

    if (uri.host == 'localhost' ||
        uri.host == '127.0.0.1' ||
        uri.host == '0.0.0.0') {
      return uri.replace(host: baseUri.host).toString();
    }

    return trimmed;
  }

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const int defaultPageSize = 10;
}
