import 'package:flutter/foundation.dart';

import '../api/auth_api.dart';
import '../models/user_model.dart';
import '../utils/cache_util.dart';
import '../utils/toast_util.dart';

class UserProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isLogin = false;
  bool _loading = false;

  UserModel? get user => _user;
  bool get isLogin => _isLogin;
  bool get loading => _loading;

  Future<void> initialize() async {
    _user = CacheUtil.readUser();
    _isLogin = CacheUtil.token.isNotEmpty;
    notifyListeners();
    if (_isLogin) {
      await refreshProfile(showError: false);
    }
  }

  Future<void> refreshProfile({bool showError = true}) async {
    if (CacheUtil.token.isEmpty) {
      return;
    }
    _loading = true;
    notifyListeners();
    try {
      _user = await AuthApi.fetchMe(showError: showError);
      _isLogin = true;
      await CacheUtil.saveUser(_user!);
    } catch (_) {
      if (showError) {
        ToastUtil.show('用户信息读取失败');
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> loginByEmailPassword({
    required String email,
    required String password,
  }) async {
    _loading = true;
    notifyListeners();
    try {
      final result = await AuthApi.loginByEmailPassword(
        email: email,
        password: password,
        showError: false,
      );
      await CacheUtil.saveToken(
        token: result.tokenValue,
        tokenName: result.tokenName,
        tokenPrefix: result.tokenPrefix,
      );
      _user = result.profile;
      if (_user != null) {
        await CacheUtil.saveUser(_user!);
      }
      _isLogin = result.tokenValue.isNotEmpty;
      ToastUtil.show('登录成功');
      return true;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> previewLogin({required String account}) async {
    final masked = account.contains('@')
        ? account
        : account.length == 11
        ? '${account.substring(0, 3)}****${account.substring(7)}'
        : account;
    _user = UserModel(
      id: 10086,
      mobileMasked: masked,
      emailMasked: account.contains('@') ? masked : '',
      nickname: '闪燃用户',
      avatarUrl: '',
      coinBalance: 0,
      memberActive: false,
      memberLevel: 0,
      token: 'preview-token',
    );
    _isLogin = true;
    await CacheUtil.saveToken(token: 'preview-token');
    await CacheUtil.saveUser(_user!);
    notifyListeners();
  }

  Future<void> updateLocalProfile({
    required String nickname,
    required String signature,
    required int gender,
  }) async {
    final current = _user ?? const UserModel();
    _user = current.copyWith(
      nickname: nickname,
      signature: signature,
      gender: gender,
    );
    await CacheUtil.saveUser(_user!);
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await AuthApi.logout();
    } catch (_) {
      // 后端未启动或 token 已失效时，也要允许前端清理登录态。
    }
    await CacheUtil.clearToken();
    await CacheUtil.clearUser();
    _user = null;
    _isLogin = false;
    notifyListeners();
  }
}
