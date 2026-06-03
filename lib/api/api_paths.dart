class ApiPaths {
  ApiPaths._();

  static const String dramaHome = '/api/dramas/home';
  static const String dramaList = '/api/dramas';
  static String dramaDetail(int dramaId) => '/api/dramas/$dramaId';
  static String dramaEpisodes(int dramaId) => '/api/dramas/$dramaId/episodes';

  // 后端若单独返回鉴权后的播放地址，只需把这里改成真实路径。
  static String episodePlay(int dramaId, int episodeId) {
    return '/api/dramas/$dramaId/episodes/$episodeId/play';
  }

  static const String playbackAds = '/api/playback-ads';
  static const String memberPlans = '/api/member-plans';

  static const String categoryList = '/api/categories';
  static const String emailRegisterCodeSend =
      '/api/auth/register/email/code/send';
  static const String register = '/api/auth/register';
  static const String loginPassword = '/api/auth/login/password';
  static const String emailPasswordResetCodeSend =
      '/api/auth/password/email/code/send';
  static const String emailPasswordReset = '/api/auth/password/email/reset';
  static const String logout = '/api/auth/logout';
  static const String userMe = '/api/user/me';
  static const String userAvatar = '/api/user/me/avatar';

  // 预留用户业务接口。后端路径不一致时，优先改这里。
  static const String favoriteList = '/api/user/favorites';
  static const String favoriteToggle = '/api/user/favorites/toggle';
  static const String historyList = '/api/user/history';
  static const String historySave = '/api/user/history';
}
