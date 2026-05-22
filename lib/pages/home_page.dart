import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../core/app_routes.dart';
import '../core/constants/app_theme.dart';
import '../models/drama_model.dart';
import '../providers/drama_provider.dart';
import '../utils/toast_util.dart';
import '../widgets/drama_card.dart';
import '../widgets/drama_search_bar.dart';
import '../widgets/loading_view.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _refreshController = RefreshController();
  int? _selectedCategoryId;

  static const _categories = [
    (null, '全部'),
    (1, '爱情'),
    (2, '修仙'),
    (3, '玄幻'),
    (4, '复仇'),
  ];

  static const _previewDramas = [
    DramaModel(
      id: 9001,
      title: '总裁的伪装恋人',
      summary: '契约婚姻里的高能反转。',
      coverUrl:
          'https://images.unsplash.com/photo-1517841905240-472988babdf9?q=80&w=900&auto=format&fit=crop',
      categoryId: 1,
      score: 9.8,
      playCount: 2350000,
      publishedEpisodeCount: 32,
      recommendFlag: 1,
    ),
    DramaModel(
      id: 9002,
      title: '演员高小定',
      summary: '名利场中的隐秘身份。',
      coverUrl:
          'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?q=80&w=900&auto=format&fit=crop',
      categoryId: 5,
      score: 9.6,
      playCount: 1860000,
      publishedEpisodeCount: 28,
    ),
    DramaModel(
      id: 9003,
      title: '复仇女王归来',
      summary: '她要拿回属于自己的一切。',
      coverUrl:
          'https://images.unsplash.com/photo-1533928214318-f2f65a19363d?q=80&w=900&auto=format&fit=crop',
      categoryId: 4,
      score: 9.7,
      playCount: 3120000,
      publishedEpisodeCount: 40,
    ),
    DramaModel(
      id: 9004,
      title: '错嫁后我爆红了',
      summary: '豪门错爱与逆袭人生。',
      coverUrl:
          'https://images.unsplash.com/photo-1544005313-94ddf0286df2?q=80&w=900&auto=format&fit=crop',
      categoryId: 1,
      score: 9.5,
      playCount: 980000,
      publishedEpisodeCount: 24,
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DramaProvider>().loadInitial();
    });
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      final provider = context.read<DramaProvider>();
      await provider.loadHome();
      await provider.refreshList(categoryId: _selectedCategoryId, keyword: '');
      _refreshController.refreshCompleted();
      _refreshController.resetNoData();
    } catch (_) {
      _refreshController.refreshFailed();
    }
  }

  Future<void> _loadMore() async {
    try {
      final provider = context.read<DramaProvider>();
      await provider.loadMore();
      provider.hasMore
          ? _refreshController.loadComplete()
          : _refreshController.loadNoData();
    } catch (_) {
      _refreshController.loadFailed();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<DramaProvider>(
          builder: (context, provider, _) {
            final dramas = _homeDramas(provider);
            final displayDramas = dramas.isEmpty ? _previewDramas : dramas;
            if (provider.loading && dramas.isEmpty) {
              return const LoadingView(message: '正在读取首页短剧');
            }
            return SmartRefresher(
              controller: _refreshController,
              enablePullUp: provider.hasMore && dramas.isNotEmpty,
              onRefresh: _refresh,
              onLoading: _loadMore,
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 104),
                children: [
                  const _HomeHeader(),
                  const SizedBox(height: 18),
                  DramaSearchBar(
                    hintText: '搜索短剧、演员、剧情',
                    readOnly: true,
                    onTap: () => AppRoutes.push(context, AppRoutes.search),
                    onSubmitted: (keyword) {
                      context.read<DramaProvider>().refreshList(
                        categoryId: _selectedCategoryId,
                        keyword: keyword,
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  _CategoryTabs(
                    selectedCategoryId: _selectedCategoryId,
                    onSelected: (id, label) {
                      setState(() => _selectedCategoryId = id);
                      context.read<DramaProvider>().refreshList(
                        categoryId: id,
                        keyword: '',
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: displayDramas.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 18,
                          mainAxisSpacing: 12,
                          mainAxisExtent: 294,
                        ),
                    itemBuilder: (context, index) =>
                        DramaCard(drama: displayDramas[index], playOnTap: true),
                  ),
                  const SizedBox(height: 26),
                  const _RwaBanner(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<DramaModel> _homeDramas(DramaProvider provider) {
    if (provider.dramas.isNotEmpty) {
      return provider.dramas;
    }
    final list = [
      ...provider.homeData.recommendList,
      ...provider.homeData.hotList,
      ...provider.homeData.latestList,
    ];
    final deduped = <int, DramaModel>{};
    for (final drama in list) {
      deduped[drama.id] = drama;
    }
    return deduped.values.toList();
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            gradient: AppTheme.flameGradient,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.local_fire_department, color: Colors.white),
        ),
        const SizedBox(width: 9),
        const Text(
          'FlashDrama',
          style: TextStyle(
            color: AppTheme.brandGold,
            fontSize: 21,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _CategoryTabs extends StatelessWidget {
  const _CategoryTabs({
    required this.selectedCategoryId,
    required this.onSelected,
  });

  final int? selectedCategoryId;
  final void Function(int? id, String label) onSelected;

  static const _items = _HomePageState._categories;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        children: _items.map((item) {
          final selected = selectedCategoryId == item.$1;
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelected(item.$1, item.$2),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.$2,
                      style: TextStyle(
                        color: selected
                            ? AppTheme.brandGold
                            : AppTheme.textSecondary,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 7),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: selected ? 32 : 0,
                      height: 3,
                      decoration: BoxDecoration(
                        color: AppTheme.brandGold,
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: selected
                            ? [
                                BoxShadow(
                                  color: AppTheme.brandGold.withValues(
                                    alpha: 0.5,
                                  ),
                                  blurRadius: 8,
                                ),
                              ]
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _RwaBanner extends StatelessWidget {
  const _RwaBanner();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => ToastUtil.show('进入分红与代币管理中心'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1F0B0B),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.brandRed.withValues(alpha: 0.24)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'RWA 股权短剧生态 · 持币享分红',
                    style: TextStyle(
                      color: AppTheme.brandGold,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    '持有 FlashCoins，自动映射白金 VIP 权益，季度分红进入内置钱包。',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.brandGold,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      '领取季度分红',
                      style: TextStyle(
                        color: AppTheme.darkBg,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.account_balance_wallet,
              color: AppTheme.brandGold.withValues(alpha: 0.35),
              size: 74,
            ),
          ],
        ),
      ),
    );
  }
}
