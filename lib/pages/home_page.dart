import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../core/app_routes.dart';
import '../core/constants/app_theme.dart';
import '../models/drama_model.dart';
import '../models/category_model.dart';
import '../providers/category_provider.dart';
import '../providers/drama_provider.dart';
import '../utils/toast_util.dart';
import '../widgets/drama_card.dart';
import '../widgets/empty_view.dart';
import '../widgets/loading_view.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _refreshController = RefreshController();
  int? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryProvider>().loadCategories().catchError((_) {});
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
      backgroundColor: Colors.transparent,
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppTheme.pageGradient),
        child: SafeArea(
          child: Consumer<DramaProvider>(
            builder: (context, provider, _) {
              final categoryProvider = context.watch<CategoryProvider>();
              final dramas = _homeDramas(provider);
              if (provider.loading && dramas.isEmpty) {
                return const LoadingView(message: '正在读取首页短剧');
              }
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                    child: Column(
                      children: [
                        const _HomeHeader(),
                        const SizedBox(height: 18),
                        _CategoryTabs(
                          categories: categoryProvider.visibleCategories,
                          selectedCategoryId: _selectedCategoryId,
                          onSelected: (id, label) {
                            setState(() => _selectedCategoryId = id);
                            context.read<DramaProvider>().refreshList(
                              categoryId: id,
                              keyword: '',
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SmartRefresher(
                      controller: _refreshController,
                      enablePullUp: provider.hasMore && dramas.isNotEmpty,
                      onRefresh: _refresh,
                      onLoading: _loadMore,
                      child: ListView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.fromLTRB(16, 18, 16, 104),
                        children: [
                          if (dramas.isEmpty)
                            EmptyView(onRetry: _refresh)
                          else
                            LayoutBuilder(
                              builder: (context, constraints) {
                                const crossAxisSpacing = 10.0;
                                const cardPadding = 5.0;
                                final itemWidth =
                                    (constraints.maxWidth - crossAxisSpacing) /
                                    2;
                                final coverWidth =
                                    itemWidth - cardPadding * 2;
                                final coverHeight = coverWidth * 4 / 3;
                                final cardHeight = coverHeight + 48;
                                return GridView.builder(
                                  shrinkWrap: true,
                                  physics:
                                      const NeverScrollableScrollPhysics(),
                                  itemCount: dramas.length,
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        crossAxisSpacing: crossAxisSpacing,
                                        mainAxisSpacing: 12,
                                        mainAxisExtent: cardHeight,
                                      ),
                                  itemBuilder: (context, index) => DramaCard(
                                    drama: dramas[index],
                                    playOnTap: true,
                                  ),
                                );
                              },
                            ),
                          const SizedBox(height: 26),
                          const _RwaBanner(),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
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
          padding: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: AppTheme.brandRed.withValues(alpha: 0.22),
                blurRadius: 10,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: Image.asset(
              'assets/images/brand/home_logo.png',
              fit: BoxFit.cover,
            ),
          ),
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
        const Spacer(),
        _SearchButton(onTap: () => AppRoutes.push(context, AppRoutes.search)),
      ],
    );
  }
}

class _SearchButton extends StatelessWidget {
  const _SearchButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: '搜索',
      onPressed: onTap,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 38, height: 38),
      icon: const Icon(
        Icons.search_rounded,
        color: Colors.white,
        size: 25,
      ),
    );
  }
}

class _CategoryTabs extends StatelessWidget {
  const _CategoryTabs({
    required this.categories,
    required this.selectedCategoryId,
    required this.onSelected,
  });

  final List<CategoryModel> categories;
  final int? selectedCategoryId;
  final void Function(int? id, String label) onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: SizedBox(
        height: 54,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: categories.length + 1,
          separatorBuilder: (_, _) => const SizedBox(width: 18),
          itemBuilder: (context, index) {
            final isAll = index == 0;
            final id = isAll ? null : categories[index - 1].id;
            final label = isAll ? '全部' : categories[index - 1].name;
            final selected = selectedCategoryId == id;
            return GestureDetector(
              onTap: () => onSelected(id, label),
              child: SizedBox(
                width: isAll ? 42 : 48,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
            );
          },
        ),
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
