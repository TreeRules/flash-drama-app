import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/app_routes.dart';
import 'core/constants/app_keys.dart';
import 'core/constants/app_theme.dart';
import 'l10n/app_language.dart';
import 'l10n/app_text.dart';
import 'providers/category_provider.dart';
import 'providers/drama_provider.dart';
import 'providers/favorite_provider.dart';
import 'providers/history_provider.dart';
import 'providers/language_provider.dart';
import 'providers/like_provider.dart';
import 'providers/player_provider.dart';
import 'providers/user_provider.dart';
import 'utils/cache_util.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await CacheUtil.init();

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: SystemUiOverlay.values,
  );
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: AppTheme.darkBg,
      systemNavigationBarColor: Colors.black,
      systemNavigationBarDividerColor: Colors.black,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const FlashDramaApp());
}

class FlashDramaApp extends StatelessWidget {
  const FlashDramaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => UserProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => DramaProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => PlayerProvider()),
        ChangeNotifierProvider(create: (_) => FavoriteProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => LikeProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => HistoryProvider()),
      ],
      child: Consumer<LanguageProvider>(
        builder: (context, languageProvider, _) {
          final language = languageProvider.current;
          return MaterialApp(
            title: AppText.of(language, 'appTitle'),
            debugShowCheckedModeBanner: false,
            navigatorKey: AppKeys.navigatorKey,
            scaffoldMessengerKey: AppKeys.scaffoldMessengerKey,
            locale: language.locale,
            supportedLocales: AppLanguage.supported
                .map((language) => language.locale)
                .toList(),
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.light,
            initialRoute: AppRoutes.splash,
            onGenerateRoute: AppRoutes.onGenerateRoute,
            builder: (context, child) {
              return ColoredBox(
                color: AppTheme.darkBg,
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () {
                    final focus = FocusManager.instance.primaryFocus;
                    focus?.unfocus();
                  },
                  child: child ?? const SizedBox.shrink(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
