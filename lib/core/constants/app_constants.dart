class AppConstants {
  AppConstants._();

  static const int successCode = 200;
  static const Set<int> successCodes = {0, 200};
  static const int unauthorizedCode = 401;
  static const String tokenKey = 'flash_drama_token';
  static const String tokenNameKey = 'flash_drama_token_name';
  static const String tokenPrefixKey = 'flash_drama_token_prefix';
  static const String userKey = 'flash_drama_user';
  static const String languageKey = 'flash_drama_language';
  static const String searchHistoryKey = 'flash_drama_search_history';
  static const String likeListKey = 'flash_drama_like_list';
  static const String favoriteListKey = 'flash_drama_favorite_list';

  static String get apiBaseUrl {
    const defined = String.fromEnvironment('API_BASE_URL');
    if (defined.isNotEmpty) {
      return defined;
    }
    return 'http://192.168.0.110:9090';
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
      return Uri(
        scheme: baseUri.scheme,
        userInfo: uri.userInfo,
        host: baseUri.host,
        port: baseUri.hasPort ? baseUri.port : 0,
        path: uri.path,
        query: uri.query,
        fragment: uri.fragment,
      ).toString();
    }

    return trimmed;
  }

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const int defaultPageSize = 20;
}
