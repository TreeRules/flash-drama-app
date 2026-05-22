import 'package:flutter/material.dart';

import '../core/constants/app_theme.dart';
import '../utils/toast_util.dart';
import '../widgets/network_image_view.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();

  static const recentSearches = ['总裁的伪装恋人', '高小定', '复仇女王', '白金会员'];
  static const guessVideos = [
    _SearchVideoItem(
      '先婚后爱',
      'https://images.unsplash.com/photo-1544005313-94ddf0286df2?q=80&w=500&auto=format&fit=crop',
    ),
    _SearchVideoItem(
      '战神归来',
      'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?q=80&w=500&auto=format&fit=crop',
    ),
    _SearchVideoItem(
      '真假千金',
      'https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=500&auto=format&fit=crop',
    ),
    _SearchVideoItem(
      '霸总追妻',
      'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?q=80&w=500&auto=format&fit=crop',
    ),
    _SearchVideoItem(
      '穿越逆袭',
      'https://images.unsplash.com/photo-1517841905240-472988babdf9?q=80&w=500&auto=format&fit=crop',
    ),
    _SearchVideoItem(
      '短剧会员',
      'https://images.unsplash.com/photo-1516410529446-2c777cb7366d?q=80&w=500&auto=format&fit=crop',
    ),
  ];
  static const hotVideos = [
    _SearchVideoItem(
      '甜宠短剧',
      'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?q=80&w=500&auto=format&fit=crop',
      heat: '98.6万',
    ),
    _SearchVideoItem(
      '重生复仇',
      'https://images.unsplash.com/photo-1533928214318-f2f65a19363d?q=80&w=500&auto=format&fit=crop',
      heat: '86.2万',
    ),
    _SearchVideoItem(
      '都市逆袭',
      'https://images.unsplash.com/photo-1492447166138-50c3889fccb1?q=80&w=500&auto=format&fit=crop',
      heat: '72.4万',
    ),
    _SearchVideoItem(
      '豪门婚约',
      'https://images.unsplash.com/photo-1512316609839-ce289d3eba0a?q=80&w=500&auto=format&fit=crop',
      heat: '61.9万',
    ),
    _SearchVideoItem(
      '修仙爽文',
      'https://images.unsplash.com/photo-1518709268805-4e9042af2176?q=80&w=500&auto=format&fit=crop',
      heat: '58.0万',
    ),
    _SearchVideoItem(
      '高能反转',
      'https://images.unsplash.com/photo-1521119989659-a83eee488004?q=80&w=500&auto=format&fit=crop',
      heat: '45.7万',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit([String? keyword]) {
    final text = (keyword ?? _controller.text).trim();
    if (text.isEmpty) {
      return;
    }
    ToastUtil.show('搜索：$text');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          children: [
            _SearchHeader(controller: _controller, onSubmitted: _submit),
            const SizedBox(height: 24),
            const _RecentSearchSection(items: recentSearches),
            const SizedBox(height: 24),
            const _VideoGridSection(title: '猜你想搜', items: guessVideos),
            const SizedBox(height: 24),
            const _VideoGridSection(
              title: '热门搜索排行榜',
              items: hotVideos,
              hot: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchHeader extends StatelessWidget {
  const _SearchHeader({required this.controller, required this.onSubmitted});

  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: '返回',
          onPressed: () => Navigator.of(context).maybePop(),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 38, height: 44),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
        ),
        Expanded(
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF2A0707).withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.search,
                  color: AppTheme.textSecondary,
                  size: 21,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: controller,
                    textInputAction: TextInputAction.search,
                    onSubmitted: onSubmitted,
                    decoration: const InputDecoration(
                      hintText: '搜索短剧、演员、剧情',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: EdgeInsets.zero,
                      isDense: true,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: '清空',
                  onPressed: controller.clear,
                  icon: const Icon(Icons.close, size: 18),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        TextButton(
          onPressed: () => onSubmitted(controller.text),
          style: TextButton.styleFrom(
            backgroundColor: AppTheme.brandRed.withValues(alpha: 0.34),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            minimumSize: const Size(0, 38),
          ),
          child: const Text(
            '搜索',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
          ),
        ),
      ],
    );
  }
}

class _SearchVideoItem {
  const _SearchVideoItem(this.title, this.imageUrl, {this.heat});

  final String title;
  final String imageUrl;
  final String? heat;
}

class _RecentSearchSection extends StatelessWidget {
  const _RecentSearchSection({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '最近搜索',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: items
              .map(
                (item) => ActionChip(
                  onPressed: () => ToastUtil.show('搜索：$item'),
                  backgroundColor: AppTheme.cardBg,
                  side: const BorderSide(color: AppTheme.border),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 10),
                  label: Text(
                    item,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _VideoGridSection extends StatelessWidget {
  const _VideoGridSection({
    required this.title,
    required this.items,
    this.hot = false,
  });

  final String title;
  final List<_SearchVideoItem> items;
  final bool hot;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
            if (hot) ...[
              const SizedBox(width: 6),
              const Icon(
                Icons.local_fire_department,
                color: AppTheme.brandGold,
                size: 18,
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 12,
            mainAxisExtent: 152,
          ),
          itemBuilder: (context, index) => _SearchVideoCard(
            item: items[index],
            rank: hot ? index + 1 : null,
          ),
        ),
      ],
    );
  }
}

class _SearchVideoCard extends StatelessWidget {
  const _SearchVideoCard({required this.item, this.rank});

  final _SearchVideoItem item;
  final int? rank;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => ToastUtil.show('搜索：${item.title}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: NetworkImageView(
                      url: item.imageUrl,
                      borderRadius: 0,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.08),
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.72),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (rank != null)
                    Positioned(
                      left: 6,
                      top: 6,
                      child: Container(
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: rank! <= 3
                              ? AppTheme.brandGold
                              : Colors.black.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$rank',
                          style: TextStyle(
                            color: rank! <= 3 ? AppTheme.darkBg : Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  if (item.heat != null)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.62),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(
                          item.heat!,
                          style: const TextStyle(
                            color: AppTheme.brandGold,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    left: 7,
                    right: 7,
                    bottom: 7,
                    child: Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
