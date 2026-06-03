import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../models/drama_model.dart';
import '../models/user_model.dart';

class CacheUtil {
  CacheUtil._();

  static late final SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static String get token => _prefs.getString(AppConstants.tokenKey) ?? '';

  static String get tokenName =>
      _prefs.getString(AppConstants.tokenNameKey) ?? 'Authorization';

  static String get tokenPrefix =>
      _prefs.getString(AppConstants.tokenPrefixKey) ?? 'Bearer';

  static Future<void> saveToken({
    required String token,
    String tokenName = 'Authorization',
    String tokenPrefix = 'Bearer',
  }) async {
    await _prefs.setString(AppConstants.tokenKey, token);
    await _prefs.setString(AppConstants.tokenNameKey, tokenName);
    await _prefs.setString(AppConstants.tokenPrefixKey, tokenPrefix);
  }

  static Future<void> clearToken() async {
    await _prefs.remove(AppConstants.tokenKey);
    await _prefs.remove(AppConstants.tokenNameKey);
    await _prefs.remove(AppConstants.tokenPrefixKey);
  }

  static Future<void> saveUser(UserModel user) async {
    await _prefs.setString(AppConstants.userKey, jsonEncode(user.toJson()));
  }

  static UserModel? readUser() {
    final raw = _prefs.getString(AppConstants.userKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      return UserModel.fromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearUser() async {
    await _prefs.remove(AppConstants.userKey);
  }

  static String get languageCode =>
      _prefs.getString(AppConstants.languageKey) ?? 'zh';

  static Future<void> saveLanguageCode(String code) async {
    await _prefs.setString(AppConstants.languageKey, code);
  }

  static List<String> readSearchHistory() {
    return _prefs.getStringList(AppConstants.searchHistoryKey) ?? const [];
  }

  static Future<void> saveSearchHistory(List<String> values) async {
    await _prefs.setStringList(AppConstants.searchHistoryKey, values);
  }

  static Future<void> clearSearchHistory() async {
    await _prefs.remove(AppConstants.searchHistoryKey);
  }

  static List<DramaModel> readDramaList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    try {
      final values = jsonDecode(raw);
      if (values is! List) {
        return const [];
      }
      return values
          .whereType<Map>()
          .map((item) => item.map((key, value) => MapEntry('$key', value)))
          .map(DramaModel.fromJson)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  static Future<void> saveDramaList(String key, List<DramaModel> values) async {
    await _prefs.setString(
      key,
      jsonEncode(values.map((item) => item.toJson()).toList()),
    );
  }
}
