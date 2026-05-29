import '../core/network/dio_client.dart';
import '../models/login_result.dart';
import '../models/user_model.dart';
import 'api_paths.dart';

class AuthApi {
  AuthApi._();

  static Future<void> sendEmailRegisterCode({
    required String email,
    String scene = 'REGISTER',
    String platform = 'APP',
    String clientType = 'flutter',
    String deviceId = '',
    String appVersion = '',
    String registerChannel = '',
    String language = 'zh-CN',
  }) {
    return DioClient.instance.post<void>(
      ApiPaths.emailRegisterCodeSend,
      data: {
        'email': email,
        'scene': scene,
        'platform': platform,
        'clientType': clientType,
        'deviceId': deviceId,
        'appVersion': appVersion,
        'registerChannel': registerChannel,
        'language': language,
      },
      decoder: (_) {},
      showLoading: true,
    );
  }

  static Future<void> registerByEmail({
    required String email,
    required String code,
    required String password,
    required String confirmPassword,
    String scene = 'REGISTER',
    String platform = 'APP',
    String deviceId = '',
    String registerChannel = '',
    String inviteCode = '',
    String appVersion = '',
    String clientType = 'flutter',
    String language = 'zh-CN',
  }) {
    return DioClient.instance.post<void>(
      ApiPaths.emailRegister,
      data: {
        'email': email,
        'code': code,
        'password': password,
        'confirmPassword': confirmPassword,
        'scene': scene,
        'platform': platform,
        'deviceId': deviceId,
        'registerChannel': registerChannel,
        'inviteCode': inviteCode,
        'appVersion': appVersion,
        'clientType': clientType,
        'language': language,
      },
      decoder: (_) {},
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
        'scene': scene,
        'platform': platform,
        'clientType': clientType,
        'deviceId': deviceId,
        'appVersion': appVersion,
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
        'scene': scene,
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

  static Future<LoginResult> loginByEmailPassword({
    required String email,
    required String password,
    String platform = 'APP',
    String deviceId = '',
    String appVersion = '',
    String clientType = 'flutter',
    String language = 'zh-CN',
    bool showError = true,
  }) {
    return DioClient.instance.post<LoginResult>(
      ApiPaths.emailLogin,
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
