import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../core/app_routes.dart';
import '../core/constants/app_theme.dart';
import '../l10n/app_text.dart';
import '../l10n/backend_text_localizer.dart';
import '../models/drama_model.dart';
import '../models/category_model.dart';
import '../providers/category_provider.dart';
import '../providers/drama_provider.dart';
import '../providers/language_provider.dart';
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
  String _selectedCategoryName = '';
  bool _hotSelected = false;
  bool _categorySwitching = false;
  int _categorySwitchToken = 0;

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
      await provider.refreshList(
        categoryId: _hotSelected ? null : _selectedCategoryId,
        keyword: '',
        hot: _hotSelected,
      );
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
              final language = context.watch<LanguageProvider>().current;
              final dramas = _homeDramas(provider);
              final emptyView = _selectedCategoryId == null && !_hotSelected
                  ? EmptyView(onRetry: _refresh)
                  : EmptyView(title: AppText.of(language, 'categoryEmpty'));
              if (provider.loading && dramas.isEmpty) {
                return LoadingView(message: AppText.of(language, 'loadingHome'));
              }
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 4, 0),
                    child: Column(
                      children: [
                        const _HomeHeader(),
                        const SizedBox(height: 6),
                        Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: _CategoryTabs(
                            categories: categoryProvider.visibleCategories,
                            selectedCategoryId: _selectedCategoryId,
                            hotSelected: _hotSelected,
                            onSelected: (id, name, hot) {
                              final switchToken = ++_categorySwitchToken;
                              setState(() {
                                _selectedCategoryId = id;
                                _selectedCategoryName = name;
                                _hotSelected = hot;
                                _categorySwitching = true;
                              });
                              final dramaProvider =
                                  context.read<DramaProvider>();
                              dramaProvider.refreshList(
                                categoryId: hot ? null : id,
                                keyword: '',
                                hot: hot,
                                showError: false,
                              ).catchError((_) {}).whenComplete(() {
                                if (!mounted ||
                                    switchToken != _categorySwitchToken) {
                                  return;
                                }
                                setState(() => _categorySwitching = false);
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _categorySwitching
                        ? LoadingView(
                            message: AppText.of(language, 'loadingCategory'),
                          )
                        : SmartRefresher(
                            controller: _refreshController,
                            enablePullUp:
                                provider.hasMore && dramas.isNotEmpty,
                            onRefresh: _refresh,
                            onLoading: _loadMore,
                            child: dramas.isEmpty
                                ? LayoutBuilder(
                                    builder: (context, constraints) {
                                      return SingleChildScrollView(
                                        keyboardDismissBehavior:
                                            ScrollViewKeyboardDismissBehavior
                                                .onDrag,
                                        physics:
                                            const AlwaysScrollableScrollPhysics(),
                                        child: ConstrainedBox(
                                          constraints: BoxConstraints(
                                            minHeight: constraints.maxHeight,
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 104,
                                            ),
                                            child: emptyView,
                                          ),
                                        ),
                                      );
                                    },
                                  )
                                : ListView(
                                    keyboardDismissBehavior:
                                        ScrollViewKeyboardDismissBehavior
                                            .onDrag,
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      18,
                                      16,
                                      104,
                                    ),
                                    children: [
                                      LayoutBuilder(
                                        builder: (context, constraints) {
                                          const crossAxisSpacing = 10.0;
                                          const cardPadding = 5.0;
                                          final itemWidth =
                                              (constraints.maxWidth -
                                                  crossAxisSpacing) /
                                              2;
                                          final coverWidth =
                                              itemWidth - cardPadding * 2;
                                          final coverHeight =
                                              coverWidth * 4 / 3;
                                          final cardHeight = coverHeight + 34;
                                          return GridView.builder(
                                            shrinkWrap: true,
                                            physics:
                                                const NeverScrollableScrollPhysics(),
                                            itemCount: dramas.length,
                                            gridDelegate:
                                                SliverGridDelegateWithFixedCrossAxisCount(
                                                  crossAxisCount: 2,
                                                  crossAxisSpacing:
                                                      crossAxisSpacing,
                                                  mainAxisSpacing: 12,
                                                  mainAxisExtent: cardHeight,
                                                ),
                                            itemBuilder: (context, index) =>
                                                DramaCard(
                                                  drama: dramas[index],
                                                  playOnTap: true,
                                                ),
                                          );
                                        },
                                      ),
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
    if (_hotSelected) {
      return provider.hot ? provider.dramas : const [];
    }
    final list = provider.dramas.isNotEmpty
        ? provider.dramas
        : [
            ...provider.homeData.recommendList,
            ...provider.homeData.hotList,
            ...provider.homeData.latestList,
          ];
    final deduped = <int, DramaModel>{};
    for (final drama in list) {
      deduped[drama.id] = drama;
    }
    final dramas = deduped.values.toList();
    final selectedCategoryId = _selectedCategoryId;
    if (selectedCategoryId == null) {
      return dramas;
    }
    final selectedCategoryName = _selectedCategoryName.trim();
    return dramas.where((drama) {
      if (drama.categoryId == selectedCategoryId) {
        return true;
      }
      return selectedCategoryName.isNotEmpty &&
          drama.categoryName.trim() == selectedCategoryName;
    }).toList();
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
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: const Text(
              'FlashDrama',
              maxLines: 1,
              style: TextStyle(
                color: AppTheme.brandGold,
                fontSize: 21,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
        const Spacer(),
        _SearchButton(
          onTap: () => AppRoutes.push(context, AppRoutes.search),
        ),
      ],
    );
  }
}

class _SearchButton extends StatelessWidget {
  const _SearchButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageProvider>().current;
    return IconButton(
      tooltip: AppText.of(language, 'search'),
      onPressed: onTap,
      padding: EdgeInsets.zero,
      alignment: Alignment.centerRight,
      constraints: const BoxConstraints.tightFor(width: 24, height: 38),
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
    required this.hotSelected,
    required this.onSelected,
  });

  final List<CategoryModel> categories;
  final int? selectedCategoryId;
  final bool hotSelected;
  final void Function(int? id, String label, bool hot) onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: SizedBox(
        height: 40,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: categories.length + 2,
          separatorBuilder: (_, _) => const SizedBox(width: 16),
          itemBuilder: (context, index) {
            final isAll = index == 0;
            final isHot = index == 1;
            final category = isAll || isHot ? null : categories[index - 2];
            final id = category?.id;
            final language = context.watch<LanguageProvider>().current;
            final label = isAll
                ? AppText.of(language, 'all')
                : isHot
                ? AppText.of(language, 'catHot')
                : BackendTextLocalizer.category(
                    context,
                    category!.name,
                  );
            final selected =
                isHot ? hotSelected : !hotSelected && selectedCategoryId == id;
            return GestureDetector(
              onTap: () => onSelected(id, category?.name ?? '', isHot),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.visible,
                      style: TextStyle(
                        color: selected
                            ? AppTheme.brandGold
                            : AppTheme.textSecondary,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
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
