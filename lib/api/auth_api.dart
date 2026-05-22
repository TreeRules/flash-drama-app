import '../core/network/dio_client.dart';
import '../models/login_result.dart';
import '../models/user_model.dart';
import '../utils/data_converter.dart';
import 'api_paths.dart';

class AuthApi {
  AuthApi._();

  static Future<void> sendSms({
    required String mobile,
    String scene = 'LOGIN',
    String platform = 'APP',
  }) {
    return DioClient.instance.post<void>(
      ApiPaths.smsSend,
      data: {'mobile': mobile, 'scene': scene, 'platform': platform},
      decoder: (_) {},
      showLoading: true,
    );
  }

  static Future<LoginResult> loginBySms({
    required String mobile,
    required String code,
    String scene = 'LOGIN',
    String platform = 'APP',
    String? deviceId,
    String? registerChannel,
  }) {
    return DioClient.instance.post<LoginResult>(
      ApiPaths.smsLogin,
      data: DataConverter.cleanParams({
        'mobile': mobile,
        'code': code,
        'scene': scene,
        'platform': platform,
        'deviceId': deviceId,
        'registerChannel': registerChannel,
      }),
      decoder: LoginResult.fromJson,
      showLoading: true,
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
