import 'package:dio/dio.dart';

import '../core/network/dio_client.dart';
import '../models/login_result.dart';
import '../models/user_model.dart';
import 'api_paths.dart';

class AuthApi {
  AuthApi._();

  static Future<void> sendEmailRegisterCode({
    required String email,
    String platform = 'APP',
    String deviceId = '',
    String appVersion = '1.0.0',
    String clientType = 'android',
    String language = 'zh-CN',
  }) {
    return DioClient.instance.post<void>(
      ApiPaths.emailRegisterCodeSend,
      data: {
        'email': email,
        'platform': platform,
        'deviceId': deviceId,
        'appVersion': appVersion,
        'clientType': clientType,
        'language': language,
      },
      decoder: (_) {},
      showLoading: true,
    );
  }

  static Future<LoginResult> register({
    required String email,
    required String code,
    required String password,
    required String confirmPassword,
    String platform = 'APP',
    String deviceId = '',
    String registerChannel = 'app',
  }) {
    return DioClient.instance.post<LoginResult>(
      ApiPaths.register,
      data: {
        'email': email,
        'code': code,
        'password': password,
        'confirmPassword': confirmPassword,
        'platform': platform,
        'deviceId': deviceId,
        'registerChannel': registerChannel,
      },
      decoder: LoginResult.fromJson,
      showLoading: true,
    );
  }

  static Future<void> sendEmailPasswordResetCode({
    required String email,
    String scene = 'RESET_PASSWORD',
    String platform = 'APP',
    String clientType = 'flutter',
    String deviceId = '',
    String appVersion = '',
    String language = 'zh-CN',
    bool showError = true,
  }) {
    return DioClient.instance.post<void>(
      ApiPaths.emailPasswordResetCodeSend,
      data: {
        'email': email,
        'deviceId': deviceId,
        'appVersion': appVersion,
        'clientType': clientType,
        'language': language,
      },
      decoder: (_) {},
      showLoading: true,
      showError: showError,
    );
  }

  static Future<void> resetEmailPassword({
    required String email,
    required String code,
    required String password,
    required String confirmPassword,
    String scene = 'RESET_PASSWORD',
    String platform = 'APP',
    String deviceId = '',
    String appVersion = '',
    String clientType = 'flutter',
    String language = 'zh-CN',
  }) {
    return DioClient.instance.post<void>(
      ApiPaths.emailPasswordReset,
      data: {
        'email': email,
        'code': code,
        'password': password,
        'confirmPassword': confirmPassword,
      },
      decoder: (_) {},
      showLoading: true,
    );
  }

  static Future<LoginResult> loginPassword({
    required String email,
    required String password,
    String platform = 'APP',
    String deviceId = '',
    String appVersion = '1.0.0',
    String clientType = 'android',
    String language = 'zh-CN',
    bool showError = true,
  }) {
    return DioClient.instance.post<LoginResult>(
      ApiPaths.loginPassword,
      data: {
        'email': email,
        'password': password,
        'platform': platform,
        'deviceId': deviceId,
        'appVersion': appVersion,
        'clientType': clientType,
        'language': language,
      },
      decoder: LoginResult.fromJson,
      showLoading: true,
      showError: showError,
    );
  }

  static Future<UserModel> uploadAvatar({
    required String filePath,
    bool showLoading = true,
    bool showError = true,
  }) {
    return DioClient.instance.post<UserModel>(
      ApiPaths.userAvatar,
      data: FormData.fromMap({'file': MultipartFile.fromFileSync(filePath)}),
      decoder: UserModel.fromJson,
      showLoading: showLoading,
      showError: showError,
    );
  }

  static Future<UserModel> updateMe({
    required String nickname,
    required String signature,
    required String avatarUrl,
    bool showLoading = true,
    bool showError = true,
  }) {
    return DioClient.instance.put<UserModel>(
      ApiPaths.userMe,
      data: {
        'nickname': nickname,
        'signature': signature,
        'avatarUrl': avatarUrl,
      },
      decoder: UserModel.fromJson,
      showLoading: showLoading,
      showError: showError,
    );
  }

  static Future<UserModel> fetchMe({
    bool showLoading = false,
    bool showError = true,
  }) {
    return DioClient.instance.get<UserModel>(
      ApiPaths.userMe,
      decoder: UserModel.fromJson,
      showLoading: showLoading,
      showError: showError,
    );
  }

  static Future<void> logout() {
    return DioClient.instance.post<void>(
      ApiPaths.logout,
      decoder: (_) {},
      showLoading: false,
      showError: false,
    );
  }
}
