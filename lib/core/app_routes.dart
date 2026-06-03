import 'package:flutter/material.dart';

import '../models/drama_model.dart';
import '../pages/category_page.dart';
import '../pages/drama_detail_page.dart';
import '../pages/language_page.dart';
import '../pages/login_page.dart';
import '../pages/main_shell_page.dart';
import '../pages/member_center_page.dart';
import '../pages/play_page.dart';
import '../pages/profile_edit_page.dart';
import '../pages/profile_page.dart';
import '../pages/register_page.dart';
import '../pages/search_page.dart';
import '../pages/splash_page.dart';

class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String category = '/category';
  static const String detail = '/detail';
  static const String play = '/play';
  static const String profile = '/profile';
  static const String profileEdit = '/profile/edit';
  static const String memberCenter = '/member-center';
  static const String search = '/search';
  static const String language = '/language';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashPage());
      case home:
        return MaterialPageRoute(builder: (_) => const MainShellPage());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginPage());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterPage());
      case category:
        return MaterialPageRoute(builder: (_) => const CategoryPage());
      case search:
        return MaterialPageRoute(builder: (_) => const SearchPage());
      case language:
        return MaterialPageRoute(builder: (_) => const LanguagePage());
      case detail:
        final args = settings.arguments;
        return MaterialPageRoute(
          builder: (_) => DramaDetailPage(
            args: args is DramaDetailPageArgs
                ? args
                : const DramaDetailPageArgs(dramaId: 0),
          ),
        );
      case play:
        final args = settings.arguments;
        return MaterialPageRoute(
          builder: (_) => PlayPage(
            args: args is PlayPageArgs ? args : const PlayPageArgs(dramaId: 0),
          ),
        );
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfilePage());
      case profileEdit:
        return MaterialPageRoute(builder: (_) => const ProfileEditPage());
      case memberCenter:
        return MaterialPageRoute(builder: (_) => const MemberCenterPage());
      default:
        return MaterialPageRoute(builder: (_) => const MainShellPage());
    }
  }

  static Future<T?> push<T>(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) {
    return Navigator.of(context).pushNamed<T>(routeName, arguments: arguments);
  }

  static Future<T?> toPlay<T>(
    BuildContext context, {
    required int dramaId,
    int? episodeId,
    int? episodeNo,
    DramaModel? initialDrama,
    String initialPlayUrl = '',
  }) {
    return push<T>(
      context,
      play,
      arguments: PlayPageArgs(
        dramaId: dramaId,
        episodeId: episodeId,
        episodeNo: episodeNo,
        initialDrama: initialDrama,
        initialPlayUrl: initialPlayUrl,
      ),
    );
  }

  static Future<T?> toDetail<T>(
    BuildContext context, {
    required int dramaId,
    DramaModel? initialDrama,
  }) {
    return push<T>(
      context,
      detail,
      arguments: DramaDetailPageArgs(
        dramaId: dramaId,
        initialDrama: initialDrama,
      ),
    );
  }

  static void back<T>(BuildContext context, [T? result]) {
    Navigator.of(context).pop<T>(result);
  }
}
