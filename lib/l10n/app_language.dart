import 'package:flutter/widgets.dart';

class AppLanguage {
  const AppLanguage({
    required this.code,
    required this.locale,
    required this.nativeName,
    required this.zhName,
  });

  final String code;
  final Locale locale;
  final String nativeName;
  final String zhName;

  static const supported = [
    AppLanguage(
      code: 'zh',
      locale: Locale('zh', 'CN'),
      nativeName: '简体中文',
      zhName: '简体中文',
    ),
    AppLanguage(
      code: 'en',
      locale: Locale('en'),
      nativeName: 'English',
      zhName: '英语',
    ),
    AppLanguage(
      code: 'ja',
      locale: Locale('ja'),
      nativeName: '日本語',
      zhName: '日语',
    ),
    AppLanguage(
      code: 'ko',
      locale: Locale('ko'),
      nativeName: '한국어',
      zhName: '韩语',
    ),
    AppLanguage(
      code: 'th',
      locale: Locale('th'),
      nativeName: 'ไทย',
      zhName: '泰语',
    ),
    AppLanguage(
      code: 'vi',
      locale: Locale('vi'),
      nativeName: 'Tiếng Việt',
      zhName: '越南语',
    ),
    AppLanguage(
      code: 'id',
      locale: Locale('id'),
      nativeName: 'Bahasa Indonesia',
      zhName: '印尼语',
    ),
    AppLanguage(
      code: 'ms',
      locale: Locale('ms'),
      nativeName: 'Bahasa Melayu',
      zhName: '马来语',
    ),
    AppLanguage(
      code: 'tl',
      locale: Locale('tl'),
      nativeName: 'Tagalog',
      zhName: '他加禄语',
    ),
    AppLanguage(
      code: 'my',
      locale: Locale('my'),
      nativeName: 'မြန်မာ',
      zhName: '缅甸语',
    ),
    AppLanguage(
      code: 'km',
      locale: Locale('km'),
      nativeName: 'ភាសាខ្មែរ',
      zhName: '高棉语',
    ),
    AppLanguage(
      code: 'lo',
      locale: Locale('lo'),
      nativeName: 'ລາວ',
      zhName: '老挝语',
    ),
    AppLanguage(
      code: 'bn',
      locale: Locale('bn'),
      nativeName: 'বাংলা',
      zhName: '孟加拉语',
    ),
    AppLanguage(
      code: 'es',
      locale: Locale('es'),
      nativeName: 'Español',
      zhName: '西班牙语',
    ),
    AppLanguage(
      code: 'fr',
      locale: Locale('fr'),
      nativeName: 'Français',
      zhName: '法语',
    ),
    AppLanguage(
      code: 'de',
      locale: Locale('de'),
      nativeName: 'Deutsch',
      zhName: '德语',
    ),
    AppLanguage(
      code: 'pt',
      locale: Locale('pt'),
      nativeName: 'Português',
      zhName: '葡萄牙语',
    ),
    AppLanguage(
      code: 'ru',
      locale: Locale('ru'),
      nativeName: 'Русский',
      zhName: '俄语',
    ),
    AppLanguage(
      code: 'ar',
      locale: Locale('ar'),
      nativeName: 'العربية',
      zhName: '阿拉伯语',
    ),
  ];

  static AppLanguage byCode(String code) {
    return supported.firstWhere(
      (language) => language.code == code,
      orElse: () => supported.first,
    );
  }
}
