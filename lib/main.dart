import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/app_routes.dart';
import 'core/constants/app_keys.dart';
import 'core/constants/app_theme.dart';
import 'providers/category_provider.dart';
import 'providers/drama_provider.dart';
import 'providers/favorite_provider.dart';
import 'providers/history_provider.dart';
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
      systemNavigationBarColor: AppTheme.darkBg,
      systemNavigationBarDividerColor: AppTheme.darkBg,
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
        ChangeNotifierProvider(create: (_) => UserProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => DramaProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => PlayerProvider()),
        ChangeNotifierProvider(create: (_) => FavoriteProvider()),
        ChangeNotifierProvider(create: (_) => LikeProvider()),
        ChangeNotifierProvider(create: (_) => HistoryProvider()),
      ],
      child: MaterialApp(
        title: 'FlashDrama',
        debugShowCheckedModeBanner: false,
        navigatorKey: AppKeys.navigatorKey,
        scaffoldMessengerKey: AppKeys.scaffoldMessengerKey,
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
      ),
    );
  }
}
