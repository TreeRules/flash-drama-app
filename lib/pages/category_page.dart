import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../core/constants/app_theme.dart';
import '../l10n/app_text.dart';
import '../providers/category_provider.dart';
import '../providers/drama_provider.dart';
import '../widgets/category_tags.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/drama_card.dart';
import '../widgets/drama_search_bar.dart';
import '../widgets/empty_view.dart';
import '../widgets/loading_view.dart';

class CategoryPage extends StatefulWidget {
  const CategoryPage({super.key});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  final _refreshController = RefreshController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<CategoryProvider>().loadCategories();
      if (mounted) {
        await context.read<DramaProvider>().refreshList(
          categoryId: null,
          keyword: '',
        );
      }
    });
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      final category = context.read<CategoryProvider>().selectedCategoryId;
      await context.read<DramaProvider>().refreshList(categoryId: category);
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
      appBar: AppTopBar(title: context.t('dramaLibrary')),
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
              child: Row(
                children: [
                  Text(
                    context.t('dramaLibrary'),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.brandGold.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppTheme.brandGold.withValues(alpha: 0.28),
                      ),
                    ),
                    child: Text(
                      context.t('allGenres'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.brandGold,
                        fontWeight: FontWeight.w900,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: DramaSearchBar(
                onSubmitted: (keyword) {
                  final category = context
                      .read<CategoryProvider>()
                      .selectedCategoryId;
                  context.read<DramaProvider>().refreshList(
                    categoryId: category,
                    keyword: keyword,
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            Consumer<CategoryProvider>(
              builder: (context, provider, _) {
                if (provider.loading && provider.categories.isEmpty) {
                  return const SizedBox(
                    height: 42,
                    child: LoadingView(message: ''),
                  );
                }
                return CategoryTags(
                  categories: provider.visibleCategories,
                  selectedCategoryId: provider.selectedCategoryId,
                  onSelected: (categoryId) {
                    provider.selectCategory(categoryId);
                    context.read<DramaProvider>().refreshList(
                      categoryId: categoryId,
                      keyword: '',
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Consumer<DramaProvider>(
                builder: (context, provider, _) {
                  if (provider.refreshing && provider.dramas.isEmpty) {
                    return LoadingView(message: context.t('loadingCategory'));
                  }
                  if (provider.dramas.isEmpty) {
                    return EmptyView(onRetry: _refresh);
                  }
                  return SmartRefresher(
                    controller: _refreshController,
                    enablePullUp: provider.hasMore,
                    onRefresh: _refresh,
                    onLoading: _loadMore,
                    child: GridView.builder(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 104),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 14,
                            mainAxisExtent: 294,
                          ),
                      itemCount: provider.dramas.length,
                      itemBuilder: (context, index) =>
                          DramaCard(drama: provider.dramas[index]),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
