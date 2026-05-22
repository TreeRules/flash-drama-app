import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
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
}
