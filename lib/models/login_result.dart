import '../utils/json_reader.dart';
import 'user_model.dart';

class LoginResult {
  const LoginResult({
    this.tokenName = 'Authorization',
    this.tokenPrefix = 'Bearer',
    this.tokenValue = '',
    this.profile,
  });

  final String tokenName;
  final String tokenPrefix;
  final String tokenValue;
  final UserModel? profile;

  factory LoginResult.fromJson(dynamic value) {
    final json = JsonReader.mapOf(value);
    return LoginResult(
      tokenName: JsonReader.string(json, const [
        'tokenName',
      ], fallback: 'Authorization'),
      tokenPrefix: JsonReader.string(json, const [
        'tokenPrefix',
      ], fallback: 'Bearer'),
      tokenValue: JsonReader.string(json, const [
        'tokenValue',
        'token',
        'accessToken',
      ]),
      profile: UserModel.fromJson(
        JsonReader.pick(json, const ['profile', 'user', 'userInfo']) ??
            const {},
      ),
    );
  }
}
