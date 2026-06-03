import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_text.dart';
import '../providers/language_provider.dart';
import 'home_page.dart';
import 'profile_page.dart';
import 'video_feed_page.dart';
import 'welfare_page.dart';

class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const HomePage(),
      VideoFeedPage(active: _index == 1),
      const WelfarePage(),
      const ProfilePage(),
    ];
    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: _BottomTextNav(
        selectedIndex: _index,
        onSelected: (index) => setState(() => _index = index),
      ),
    );
  }
}

class _BottomTextNav extends StatelessWidget {
  const _BottomTextNav({required this.selectedIndex, required this.onSelected});

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageProvider>().current;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final labels = [
      AppText.of(language, 'navHome'),
      AppText.of(language, 'navVideo'),
      AppText.of(language, 'navWelfare'),
      AppText.of(language, 'navProfile'),
    ];
    const icons = [
      Icons.home_outlined,
      Icons.smart_display_outlined,
      Icons.card_giftcard_outlined,
      Icons.person_outline,
    ];
    return ColoredBox(
      color: Colors.black,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: const BoxDecoration(
              color: Color(0xF022070B),
              boxShadow: [
                BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 14,
                  offset: Offset(0, -6),
                ),
              ],
            ),
            child: SizedBox(
              height: 58,
              child: Row(
                children: [
                  for (var i = 0; i < labels.length; i++)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onSelected(i),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                icons[i],
                                color: selectedIndex == i
                                    ? const Color(0xFFFFC400)
                                    : Colors.white70,
                                size: 20,
                              ),
                              const SizedBox(height: 3),
                              SizedBox(
                                width: double.infinity,
                                height: 14,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    labels[i],
                                    maxLines: 1,
                                    overflow: TextOverflow.visible,
                                    style: TextStyle(
                                      color: selectedIndex == i
                                          ? const Color(0xFFFFC400)
                                          : Colors.white70,
                                      fontSize: 12,
                                      fontWeight: selectedIndex == i
                                          ? FontWeight.w900
                                          : FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SizedBox(height: bottomInset),
        ],
      ),
    );
  }
}
