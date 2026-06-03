import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_theme.dart';
import '../l10n/app_text.dart';
import '../providers/language_provider.dart';

class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    super.key,
    required this.title,
    this.showBackButton = true,
    this.actions,
    this.backgroundColor,
  });

  final String title;
  final bool showBackButton;
  final List<Widget>? actions;
  final Color? backgroundColor;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageProvider>().current;
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: backgroundColor ?? AppTheme.darkBg,
      titleSpacing: showBackButton ? 0 : 18,
      leading: showBackButton
          ? IconButton(
              tooltip: AppText.of(language, 'back'),
              onPressed: () {
                final navigator = Navigator.of(context);
                if (navigator.canPop()) {
                  navigator.maybePop();
                  return;
                }
                SystemNavigator.pop();
              },
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            )
          : null,
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: AppTheme.textMain,
          fontSize: 18,
          fontWeight: FontWeight.w900,
        ),
      ),
      actions: actions,
    );
  }
}
