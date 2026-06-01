import '../utils/json_reader.dart';

class UserModel {
  const UserModel({
    this.id = 0,
    this.username = '',
    this.mobileMasked = '',
    this.email = '',
    this.emailMasked = '',
    this.nickname = '',
    this.avatarUrl = '',
    this.signature = '',
    this.gender = 0,
    this.redFruitId = '',
    this.avatarPendant = '',
    this.backgroundImageUrl = '',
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
  final String username;
  final String mobileMasked;
  final String email;
  final String emailMasked;
  final String nickname;
  final String avatarUrl;
  final String signature;
  final int gender;
  final String redFruitId;
  final String avatarPendant;
  final String backgroundImageUrl;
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
    if (username.isNotEmpty) {
      return username;
    }
    if (email.isNotEmpty) {
      return email;
    }
    if (emailMasked.isNotEmpty) {
      return emailMasked;
    }
    return '未登录用户';
  }

  factory UserModel.fromJson(dynamic value) {
    final json = JsonReader.mapOf(value);
    return UserModel(
      id: JsonReader.intValue(json, const ['id', 'userId', '用户id']),
      username: JsonReader.string(json, const [
        'username',
        'account',
        'loginName',
      ]),
      mobileMasked: JsonReader.string(json, const [
        'mobileMasked',
        'mobile',
        'phone',
      ]),
      emailMasked: JsonReader.string(json, const [
        'emailMasked',
        'mail',
      ]),
      email: JsonReader.string(json, const ['email']),
      nickname: JsonReader.string(json, const [
        'nickname',
        'nickName',
        'userName',
        '用户昵称',
      ]),
      avatarUrl: JsonReader.string(json, const ['avatarUrl', 'avatar', '头像']),
      signature: JsonReader.string(json, const [
        'signature',
        'bio',
        'intro',
        '个人签名',
      ]),
      gender: JsonReader.intValue(json, const ['gender']),
      redFruitId: JsonReader.string(json, const [
        'redFruitId',
        'red_fruit_id',
        'hongGuoId',
        '红果号',
      ]),
      avatarPendant: JsonReader.string(json, const [
        'avatarPendant',
        'avatar_pendant',
        '头像挂件',
      ]),
      backgroundImageUrl: JsonReader.string(json, const [
        'backgroundImageUrl',
        'background_image_url',
        'profileBackground',
        '背景图',
      ]),
      registerPlatform: JsonReader.string(json, const [
        'registerPlatform',
        'register_platform',
      ]),
      coinBalance: JsonReader.intValue(json, const [
        'coinBalance',
        'coin_balance',
        'coins',
        'flashCoins',
        'flash_coin_balance',
      ]),
      memberActive: JsonReader.boolValue(json, const [
        'memberActive',
        'member_active',
        'isMember',
        'isVip',
        'vipActive',
        'vip_active',
      ]),
      memberLevel: JsonReader.intValue(json, const [
        'memberLevel',
        'member_level',
        'vipLevel',
        'vip_level',
      ]),
      memberExpiredAt: JsonReader.dateTime(json, const [
        'memberExpiredAt',
        'member_expired_at',
        'vipExpiredAt',
        'vip_expired_at',
        'memberExpireTime',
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
      'username': username,
      'mobileMasked': mobileMasked,
      'email': email,
      'emailMasked': emailMasked,
      'nickname': nickname,
      'avatarUrl': avatarUrl,
      'signature': signature,
      'gender': gender,
      'redFruitId': redFruitId,
      'avatarPendant': avatarPendant,
      'backgroundImageUrl': backgroundImageUrl,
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

  UserModel copyWith({
    int? id,
    String? username,
    String? mobileMasked,
    String? email,
    String? emailMasked,
    String? nickname,
    String? avatarUrl,
    String? signature,
    int? gender,
    String? redFruitId,
    String? avatarPendant,
    String? backgroundImageUrl,
    String? registerPlatform,
    int? coinBalance,
    bool? memberActive,
    int? memberLevel,
    DateTime? memberExpiredAt,
    bool clearMemberExpiredAt = false,
    int? status,
    DateTime? lastLoginAt,
    bool clearLastLoginAt = false,
    String? token,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      mobileMasked: mobileMasked ?? this.mobileMasked,
      email: email ?? this.email,
      emailMasked: emailMasked ?? this.emailMasked,
      nickname: nickname ?? this.nickname,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      signature: signature ?? this.signature,
      gender: gender ?? this.gender,
      redFruitId: redFruitId ?? this.redFruitId,
      avatarPendant: avatarPendant ?? this.avatarPendant,
      backgroundImageUrl: backgroundImageUrl ?? this.backgroundImageUrl,
      registerPlatform: registerPlatform ?? this.registerPlatform,
      coinBalance: coinBalance ?? this.coinBalance,
      memberActive: memberActive ?? this.memberActive,
      memberLevel: memberLevel ?? this.memberLevel,
      memberExpiredAt: clearMemberExpiredAt
          ? null
          : memberExpiredAt ?? this.memberExpiredAt,
      status: status ?? this.status,
      lastLoginAt: clearLastLoginAt ? null : lastLoginAt ?? this.lastLoginAt,
      token: token ?? this.token,
    );
  }
}
