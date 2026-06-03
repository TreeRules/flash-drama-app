import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../providers/language_provider.dart';
import '../utils/cache_util.dart';
import 'app_language.dart';
import 'app_text.dart';

class BackendTextLocalizer {
  BackendTextLocalizer._();

  static const _categoryKeys = <String, String>{
    '\u70ed\u64ad': 'catHot',
    '\u7231\u60c5': 'catLove',
    '\u590d\u4ec7': 'catRevenge',
    '\u8c6a\u95e8': 'catRich',
    '\u9006\u88ad': 'catCounterattack',
    '\u5bb6\u5ead': 'catFamily',
    '\u5947\u5e7b': 'catFantasy',
  };

  static const _dramaTitleKeys = <String, String>{
    '\u8d22\u795e\u8bf7\u5f52\u4f4d': 'dramaWealthGod',
    '\u4e1c\u5382\u897f\u5382': 'dramaEastWestDepot',
    '\u4e0b\u4e00\u7ad9\uff0c\u56de\u5bb6': 'dramaNextStopHome',
    '\u51b0\u76d2\u751f\u8def': 'dramaIceBoxSurvival',
    '\u5982\u679c\u601d\u5ff5\u6709\u58f0': 'dramaMissingVoice',
    '\u706f\u706b\u9611\u73ca\u5904': 'dramaLightsDim',
    '\u59bb\u5b50\u7684\u79d8\u5bc6': 'dramaWifeSecret',
  };

  static String category(BuildContext context, String text) {
    return _localized(
      context.watch<LanguageProvider>().current,
      text,
      _categoryKeys,
      'genericCategory',
    );
  }

  static String title(BuildContext context, String text) {
    return _localized(
      context.watch<LanguageProvider>().current,
      text,
      _dramaTitleKeys,
      'genericDrama',
      useFallbackForUnknownCjk: false,
    );
  }

  static String cachedCategory(String text) {
    return _localized(
      AppLanguage.byCode(CacheUtil.languageCode),
      text,
      _categoryKeys,
      'genericCategory',
    );
  }

  static String cachedTitle(String text) {
    return _localized(
      AppLanguage.byCode(CacheUtil.languageCode),
      text,
      _dramaTitleKeys,
      'genericDrama',
      useFallbackForUnknownCjk: false,
    );
  }

  static String cachedKey(String key) {
    return _keyText(AppLanguage.byCode(CacheUtil.languageCode), key);
  }

  static String _localized(
    AppLanguage language,
    String text,
    Map<String, String> knownKeys,
    String fallbackKey, {
    bool useFallbackForUnknownCjk = true,
  }) {
    final normalized = text.trim();
    final key = knownKeys[normalized];
    if (key != null) {
      return _keyText(language, key, fallbackKey: fallbackKey);
    }
    if (_containsCjk(normalized)) {
      return useFallbackForUnknownCjk
          ? _fallback(language, fallbackKey)
          : normalized;
    }
    return normalized;
  }

  static String _keyText(
    AppLanguage language,
    String key, {
    String? fallbackKey,
  }) {
    final appText = AppText.maybeOf(language, key);
    if (appText != null) {
      return appText;
    }
    if (fallbackKey != null) {
      return _fallback(language, fallbackKey);
    }
    return key;
  }

  static String _fallback(AppLanguage language, String key) {
    return AppText.of(language, key);
  }

  static bool _containsCjk(String text) {
    return text.runes.any(
      (rune) =>
          (rune >= 0x3400 && rune <= 0x9fff) ||
          (rune >= 0xf900 && rune <= 0xfaff),
    );
  }
}
