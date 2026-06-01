import 'dart:async';
import 'dart:io';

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
      final fetchedUser = await AuthApi.fetchMe(showError: showError);
      final current = _user;
      _user = fetchedUser.copyWith(
        username: fetchedUser.username.isEmpty ? current?.username : null,
        email: fetchedUser.email.isEmpty ? current?.email : null,
        avatarUrl: fetchedUser.avatarUrl.isEmpty ? current?.avatarUrl : null,
      );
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
      final result = await AuthApi.loginPassword(
        email: email,
        password: password,
        showError: false,
      );
      await CacheUtil.saveToken(
        token: result.tokenValue,
        tokenName: result.tokenName,
        tokenPrefix: result.tokenPrefix,
      );
      _user = result.profile?.copyWith(username: email, email: email);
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

  Future<bool> register({
    required String email,
    required String code,
    required String password,
    required String confirmPassword,
  }) async {
    _loading = true;
    notifyListeners();
    try {
      final result = await AuthApi.register(
        email: email,
        code: code,
        password: password,
        confirmPassword: confirmPassword,
      );
      await CacheUtil.saveToken(
        token: result.tokenValue,
        tokenName: result.tokenName,
        tokenPrefix: result.tokenPrefix,
      );
      _user = result.profile?.copyWith(username: email, email: email);
      if (_user != null) {
        await CacheUtil.saveUser(_user!);
      }
      _isLogin = result.tokenValue.isNotEmpty;
      ToastUtil.show('注册成功');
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
      username: account,
      mobileMasked: masked,
      email: account.contains('@') ? account : '',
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
    String? avatarUrl,
  }) async {
    final current = _user ?? const UserModel();
    final localUser = current.copyWith(
      nickname: nickname,
      signature: signature,
      gender: gender,
      avatarUrl: avatarUrl ?? current.avatarUrl,
    );
    _user = localUser;
    await CacheUtil.saveUser(localUser);
    notifyListeners();

    if (CacheUtil.token.isEmpty || CacheUtil.token == 'preview-token') {
      return;
    }

    unawaited(
      _syncProfileToRemote(
        current: current,
        localUser: localUser,
        nickname: nickname,
        signature: signature,
      ),
    );
  }

  Future<void> _syncProfileToRemote({
    required UserModel current,
    required UserModel localUser,
    required String nickname,
    required String signature,
  }) async {
    var remoteAvatarUrl = localUser.avatarUrl;
    try {
      if (_isLocalFilePath(remoteAvatarUrl)) {
        final avatarUser = await AuthApi.uploadAvatar(
          filePath: remoteAvatarUrl,
          showLoading: false,
          showError: false,
        );
        remoteAvatarUrl = avatarUser.avatarUrl;
      }
      final updatedUser = await AuthApi.updateMe(
        nickname: nickname,
        signature: signature,
        avatarUrl: remoteAvatarUrl,
        showLoading: false,
        showError: false,
      );
      final visibleUser = _user;
      if (visibleUser == null ||
          visibleUser.nickname != localUser.nickname ||
          visibleUser.signature != localUser.signature ||
          visibleUser.avatarUrl != localUser.avatarUrl) {
        return;
      }
      _user = updatedUser.copyWith(
        username: updatedUser.username.isEmpty ? current.username : null,
        email: updatedUser.email.isEmpty ? current.email : null,
        emailMasked: updatedUser.emailMasked.isEmpty
            ? current.emailMasked
            : null,
        nickname: updatedUser.nickname.isEmpty ? nickname : null,
        signature: updatedUser.signature.isEmpty ? signature : null,
        avatarUrl: updatedUser.avatarUrl.isEmpty ? localUser.avatarUrl : null,
      );
      await CacheUtil.saveUser(_user!);
      notifyListeners();
    } catch (_) {
      // Keep the local profile visible when the backend token has expired.
    }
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

bool _isLocalFilePath(String value) {
  if (value.isEmpty) {
    return false;
  }
  final uri = Uri.tryParse(value);
  if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
    return false;
  }
  return File(value).existsSync();
}
