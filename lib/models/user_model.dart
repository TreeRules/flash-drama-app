import '../utils/json_reader.dart';

class UserModel {
  const UserModel({
    this.id = 0,
    this.mobileMasked = '',
    this.nickname = '',
    this.avatarUrl = '',
    this.gender = 0,
    this.registerPlatform = '',
    this.coinBalance = 0,
    this.memberActive = false,
    this.memberLevel = 0,
    this.memberExpiredAt,
    this.status = 0,
    this.lastLoginAt,
    this.token = '',
  });

  final int id;
  final String mobileMasked;
  final String nickname;
  final String avatarUrl;
  final int gender;
  final String registerPlatform;
  final int coinBalance;
  final bool memberActive;
  final int memberLevel;
  final DateTime? memberExpiredAt;
  final int status;
  final DateTime? lastLoginAt;
  final String token;

  String get displayName {
    if (nickname.isNotEmpty) {
      return nickname;
    }
    if (mobileMasked.isNotEmpty) {
      return mobileMasked;
    }
    return '未登录用户';
  }

  factory UserModel.fromJson(dynamic value) {
    final json = JsonReader.mapOf(value);
    return UserModel(
      id: JsonReader.intValue(json, const ['id', 'userId', '用户id']),
      mobileMasked: JsonReader.string(json, const [
        'mobileMasked',
        'mobile',
        'phone',
      ]),
      nickname: JsonReader.string(json, const [
        'nickname',
        'nickName',
        'userName',
        '用户昵称',
      ]),
      avatarUrl: JsonReader.string(json, const ['avatarUrl', 'avatar', '头像']),
      gender: JsonReader.intValue(json, const ['gender']),
      registerPlatform: JsonReader.string(json, const [
        'registerPlatform',
        'register_platform',
      ]),
      coinBalance: JsonReader.intValue(json, const [
        'coinBalance',
        'coin_balance',
      ]),
      memberActive: JsonReader.boolValue(json, const [
        'memberActive',
        'member_active',
        'isMember',
      ]),
      memberLevel: JsonReader.intValue(json, const [
        'memberLevel',
        'member_level',
      ]),
      memberExpiredAt: JsonReader.dateTime(json, const [
        'memberExpiredAt',
        'member_expired_at',
      ]),
      status: JsonReader.intValue(json, const ['status']),
      lastLoginAt: JsonReader.dateTime(json, const [
        'lastLoginAt',
        'last_login_at',
      ]),
      token: JsonReader.string(json, const [
        'token',
        'tokenValue',
        'accessToken',
      ]),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mobileMasked': mobileMasked,
      'nickname': nickname,
      'avatarUrl': avatarUrl,
      'gender': gender,
      'registerPlatform': registerPlatform,
      'coinBalance': coinBalance,
      'memberActive': memberActive,
      'memberLevel': memberLevel,
      'memberExpiredAt': memberExpiredAt?.toIso8601String(),
      'status': status,
      'lastLoginAt': lastLoginAt?.toIso8601String(),
      'token': token,
    };
  }
}
