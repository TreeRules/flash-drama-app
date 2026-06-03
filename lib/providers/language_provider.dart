import 'package:flutter/foundation.dart';

import '../l10n/app_language.dart';
import '../utils/cache_util.dart';

class LanguageProvider extends ChangeNotifier {
  AppLanguage _current = AppLanguage.supported.first;

  AppLanguage get current => _current;

  void initialize() {
    _current = AppLanguage.byCode(CacheUtil.languageCode);
  }

  Future<void> setLanguage(AppLanguage language) async {
    if (_current.code == language.code) {
      return;
    }
    _current = language;
    notifyListeners();
    await CacheUtil.saveLanguageCode(language.code);
  }
}
