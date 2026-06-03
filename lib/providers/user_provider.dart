import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../api/auth_api.dart';
import '../l10n/app_text.dart';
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
    if (CacheUtil.token == 'preview-token') {
      await CacheUtil.clearToken();
      await CacheUtil.clearUser();
    }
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
      _user = _mergeLocalProfile(fetchedUser, current);
      _isLogin = true;
      await CacheUtil.saveUser(_user!);
    } catch (_) {
      if (showError) {
        ToastUtil.show(AppText.cached('userInfoLoadFailed'));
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
      final cachedUser = CacheUtil.readUser();
      final loginUser =
          result.profile ?? UserModel(username: email, email: email);
      _user = _mergeLocalProfile(loginUser, cachedUser, account: email);
      await CacheUtil.saveUser(_user!);
      _isLogin = result.tokenValue.isNotEmpty;
      ToastUtil.show(AppText.cached('loginSuccess'));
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
      final cachedUser = CacheUtil.readUser();
      final loginUser =
          result.profile ?? UserModel(username: email, email: email);
      _user = _mergeLocalProfile(loginUser, cachedUser, account: email);
      await CacheUtil.saveUser(_user!);
      _isLogin = result.tokenValue.isNotEmpty;
      ToastUtil.show(AppText.cached('registerSuccess'));
      return true;
    } finally {
      _loading = false;
      notifyListeners();
    }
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

  Future<void> activateLocalMembership({
    required int days,
    int memberLevel = 1,
  }) async {
    final current =
        _user ??
        UserModel(
          id: 10086,
          username: 'preview-member',
          nickname: AppText.cached('flashUser'),
          token: CacheUtil.token,
        );
    final localUser = current.copyWith(
      memberActive: true,
      memberLevel: memberLevel <= 0 ? 1 : memberLevel,
      memberExpiredAt: DateTime.now().add(Duration(days: days)),
    );
    _user = localUser;
    _isLogin = true;
    await CacheUtil.saveUser(localUser);
    notifyListeners();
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

  UserModel _mergeLocalProfile(
    UserModel remote,
    UserModel? local, {
    String account = '',
  }) {
    final sameUser = _isSameUser(remote, local, account);
    final localNickname = sameUser ? local?.nickname.trim() ?? '' : '';
    final localSignature = sameUser ? local?.signature.trim() ?? '' : '';
    final localAvatarUrl = sameUser ? local?.avatarUrl.trim() ?? '' : '';
    final keepLocalMembership =
        sameUser && !remote.memberActive && _hasActiveLocalMembership(local);
    final remoteNickname = remote.nickname.trim();
    final remoteSignature = remote.signature.trim();
    final remoteAvatarUrl = remote.avatarUrl.trim();
    final accountText = account.trim();
    final localUsername = sameUser ? local?.username.trim() ?? '' : '';
    final localEmail = sameUser ? local?.email.trim() ?? '' : '';
    final localEmailMasked = sameUser ? local?.emailMasked.trim() ?? '' : '';
    final localMobileMasked = sameUser ? local?.mobileMasked.trim() ?? '' : '';

    return remote.copyWith(
      username: remote.username.isEmpty
          ? (localUsername.isNotEmpty ? localUsername : accountText)
          : null,
      email: remote.email.isEmpty
          ? (localEmail.isNotEmpty ? localEmail : accountText)
          : null,
      emailMasked: remote.emailMasked.isEmpty && localEmailMasked.isNotEmpty
          ? localEmailMasked
          : null,
      mobileMasked: remote.mobileMasked.isEmpty && localMobileMasked.isNotEmpty
          ? localMobileMasked
          : null,
      nickname: _shouldKeepLocalNickname(remoteNickname, localNickname)
          ? localNickname
          : null,
      signature: remoteSignature.isEmpty && localSignature.isNotEmpty
          ? localSignature
          : null,
      avatarUrl: remoteAvatarUrl.isEmpty && localAvatarUrl.isNotEmpty
          ? localAvatarUrl
          : null,
      memberActive: keepLocalMembership ? true : null,
      memberLevel: keepLocalMembership && local!.memberLevel > 0
          ? local.memberLevel
          : null,
      memberExpiredAt: keepLocalMembership ? local!.memberExpiredAt : null,
    );
  }

  bool _isSameUser(UserModel remote, UserModel? local, String account) {
    if (local == null) {
      return false;
    }
    final normalizedAccount = account.trim().toLowerCase();
    if (normalizedAccount.isNotEmpty) {
      final remoteAccountKeys = {
        remote.username.trim().toLowerCase(),
        remote.email.trim().toLowerCase(),
        remote.emailMasked.trim().toLowerCase(),
      }..remove('');
      final localAccountKeys = {
        local.username.trim().toLowerCase(),
        local.email.trim().toLowerCase(),
        local.emailMasked.trim().toLowerCase(),
      }..remove('');
      if (remoteAccountKeys.contains(normalizedAccount) ||
          localAccountKeys.contains(normalizedAccount)) {
        return true;
      }
      if (localAccountKeys.isNotEmpty) {
        return false;
      }
    }
    if (remote.id > 0 && local.id > 0) {
      if (remote.id == local.id) {
        return true;
      }
    }
    final values = [
      remote.username,
      remote.email,
      remote.emailMasked,
      local.username,
      local.email,
      local.emailMasked,
    ].map((item) => item.trim().toLowerCase()).where((item) => item.isNotEmpty);
    if (normalizedAccount.isNotEmpty && values.contains(normalizedAccount)) {
      return true;
    }
    final remoteKeys = {
      remote.username.trim().toLowerCase(),
      remote.email.trim().toLowerCase(),
      remote.emailMasked.trim().toLowerCase(),
    }..remove('');
    final localKeys = {
      local.username.trim().toLowerCase(),
      local.email.trim().toLowerCase(),
      local.emailMasked.trim().toLowerCase(),
    }..remove('');
    return remoteKeys.intersection(localKeys).isNotEmpty;
  }

  bool _hasActiveLocalMembership(UserModel? local) {
    if (local?.memberActive != true) {
      return false;
    }
    final expiredAt = local!.memberExpiredAt;
    return expiredAt == null || expiredAt.isAfter(DateTime.now());
  }

  bool _shouldKeepLocalNickname(String remote, String local) {
    if (local.isEmpty || local == AppText.cached('flashUser')) {
      return false;
    }
    return remote.isEmpty || remote == AppText.cached('flashUser');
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
