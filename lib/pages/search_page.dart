import 'dart:math';

import 'package:flutter/material.dart';

import '../api/drama_api.dart';
import '../core/app_routes.dart';
import '../core/constants/app_theme.dart';
import '../l10n/app_text.dart';
import '../models/drama_model.dart';
import '../utils/cache_util.dart';
import '../widgets/drama_card.dart';
import '../widgets/empty_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/network_image_view.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();
  List<String> _searchHistory = const [];
  List<DramaModel> _hotRecommendations = const [];
  bool _recommendationLoading = false;

  @override
  void initState() {
    super.initState();
    _searchHistory = CacheUtil.readSearchHistory();
    _loadRecommendations();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadRecommendations() async {
    setState(() => _recommendationLoading = true);
    try {
      final page = await DramaApi.fetchList(pageSize: 24, showError: false);
      final dramas = page.list.where((item) => item.id > 0).toList()
        ..shuffle(Random());
      if (!mounted) {
        return;
      }
      setState(() => _hotRecommendations = dramas.take(6).toList());
    } finally {
      if (mounted) {
        setState(() => _recommendationLoading = false);
      }
    }
  }

  Future<void> _submit([String? keyword]) async {
    final text = (keyword ?? _controller.text).trim();
    if (text.isEmpty) {
      return;
    }
    _controller.text = text;
    await _saveSearchKeyword(text);
    if (!mounted) {
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => _SearchResultPage(keyword: text)),
    );
    if (mounted) {
      setState(() => _searchHistory = CacheUtil.readSearchHistory());
    }
  }

  Future<void> _saveSearchKeyword(String keyword) async {
    final next = await _saveSearchKeywordToCache(keyword);
    setState(() => _searchHistory = next);
  }

  Future<void> _clearSearchHistory() async {
    if (_searchHistory.isEmpty) {
      await _showNoSearchHistoryDialog();
      return;
    }
    setState(() => _searchHistory = const []);
    await CacheUtil.clearSearchHistory();
  }

  Future<void> _showNoSearchHistoryDialog() {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2A090D),
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Text(
            context.t('noSearchHistory'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.brandGold,
              ),
              child: Text(context.t('confirm')),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppTheme.pageGradient),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: _SearchHeader(
                  controller: _controller,
                  onSubmitted: _submit,
                ),
              ),
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    return _SearchHomeView(
      history: _searchHistory,
      recommendations: _hotRecommendations,
      recommendationLoading: _recommendationLoading,
      onHistoryTap: _submit,
      onClearHistory: _clearSearchHistory,
      onRemoveHistory: _removeSearchKeyword,
    );
  }

  Future<void> _removeSearchKeyword(String keyword) async {
    final next = _searchHistory.where((item) => item != keyword).toList();
    setState(() => _searchHistory = next);
    await CacheUtil.saveSearchHistory(next);
  }
}

class _SearchResultPage extends StatefulWidget {
  const _SearchResultPage({required this.keyword});

  final String keyword;

  @override
  State<_SearchResultPage> createState() => _SearchResultPageState();
}

class _SearchResultPageState extends State<_SearchResultPage> {
  late final TextEditingController _controller;
  final List<DramaModel> _results = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.keyword);
    _loadResults();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadResults() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _loading) {
      return;
    }
    setState(() => _loading = true);
    try {
      final page = await DramaApi.fetchList(keyword: text, pageSize: 20);
      if (!mounted) {
        return;
      }
      setState(() {
        _results
          ..clear()
          ..addAll(page.list);
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _submit([String? keyword]) async {
    final text = (keyword ?? _controller.text).trim();
    if (text.isEmpty) {
      return;
    }
    _controller.text = text;
    await _saveSearchKeywordToCache(text);
    if (!mounted) {
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => _SearchResultPage(keyword: text)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppTheme.pageGradient),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: _SearchHeader(
                  controller: _controller,
                  onSubmitted: _submit,
                ),
              ),
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return LoadingView(message: context.t('loadingSearch'));
    }
    if (_results.isEmpty) {
      return EmptyView(
        title: context.t('noSearchResults'),
        onRetry: _loadResults,
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        const crossAxisSpacing = 18.0;
        const cardPadding = 5.0;
        final itemWidth = (constraints.maxWidth - 36 - crossAxisSpacing) / 2;
        final coverWidth = itemWidth - cardPadding * 2;
        final coverHeight = coverWidth * 4 / 3;
        final cardHeight = coverHeight + 34;
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 104),
          itemCount: _results.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: crossAxisSpacing,
            mainAxisSpacing: 14,
            mainAxisExtent: cardHeight,
          ),
          itemBuilder: (context, index) => DramaCard(
            drama: _results[index],
            playOnTap: true,
          ),
        );
      },
    );
  }
}

Future<List<String>> _saveSearchKeywordToCache(String keyword) async {
  final next = [
    keyword,
    ...CacheUtil.readSearchHistory().where((item) => item != keyword),
  ].take(6).toList();
  await CacheUtil.saveSearchHistory(next);
  return next;
}

class _SearchHomeView extends StatelessWidget {
  const _SearchHomeView({
    required this.history,
    required this.recommendations,
    required this.recommendationLoading,
    required this.onHistoryTap,
    required this.onClearHistory,
    required this.onRemoveHistory,
  });

  final List<String> history;
  final List<DramaModel> recommendations;
  final bool recommendationLoading;
  final ValueChanged<String> onHistoryTap;
  final VoidCallback onClearHistory;
  final ValueChanged<String> onRemoveHistory;

  @override
  Widget build(BuildContext context) {
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
      children: [
        _RecentSearchSection(
          history: history,
          onTap: onHistoryTap,
          onClear: onClearHistory,
          onRemove: onRemoveHistory,
        ),
        const SizedBox(height: 22),
        _HotRecommendationsSection(
          dramas: recommendations,
          loading: recommendationLoading,
        ),
      ],
    );
  }
}

class _RecentSearchSection extends StatelessWidget {
  const _RecentSearchSection({
    required this.history,
    required this.onTap,
    required this.onClear,
    required this.onRemove,
  });

  final List<String> history;
  final ValueChanged<String> onTap;
  final VoidCallback onClear;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    final rows = history.isEmpty ? 1 : (history.length / 2).ceil();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              context.t('recentSearches'),
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
            const Spacer(),
            IconButton(
              tooltip: context.t('clear'),
              onPressed: onClear,
              constraints: const BoxConstraints.tightFor(
                width: 34,
                height: 34,
              ),
              padding: EdgeInsets.zero,
              icon: Icon(
                Icons.delete_outline,
                color: history.isEmpty ? Colors.white24 : Colors.white70,
                size: 20,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (history.isEmpty)
          SizedBox(
            height: 30,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                context.t('noSearchHistory'),
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          )
        else
          SizedBox(
            height: (rows * 40).toDouble(),
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: history.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisExtent: 40,
                crossAxisSpacing: 18,
              ),
              itemBuilder: (context, index) {
                final text = history[index];
                return Container(
                  margin: const EdgeInsets.only(right: 2, bottom: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A0707).withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => onTap(text),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 10),
                            child: Text(
                              text,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: context.t('clear'),
                        onPressed: () => onRemove(text),
                        constraints: const BoxConstraints.tightFor(
                          width: 30,
                          height: 30,
                        ),
                        padding: EdgeInsets.zero,
                        icon: const Icon(
                          Icons.close,
                          color: Colors.white70,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _HotRecommendationsSection extends StatelessWidget {
  const _HotRecommendationsSection({
    required this.dramas,
    required this.loading,
  });

  final List<DramaModel> dramas;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.t('hotSearchRecommendations'),
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 12),
        if (loading && dramas.isEmpty)
          const SizedBox(
            height: 110,
            child: Center(
              child: CircularProgressIndicator(
                color: AppTheme.brandGold,
                strokeWidth: 2.6,
              ),
            ),
          )
        else if (dramas.isEmpty)
          SizedBox(
            height: 64,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                context.t('noHotSearchRecommendations'),
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 10.0;
              final itemWidth = (constraints.maxWidth - spacing * 2) / 3;
              final itemHeight = itemWidth * 4 / 3 + 32;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: min(dramas.length, 6),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: spacing,
                  mainAxisSpacing: 14,
                  mainAxisExtent: itemHeight,
                ),
                itemBuilder: (context, index) =>
                    _HotDramaCard(drama: dramas[index]),
              );
            },
          ),
      ],
    );
  }
}

class _HotDramaCard extends StatelessWidget {
  const _HotDramaCard({required this.drama});

  final DramaModel drama;

  @override
  Widget build(BuildContext context) {
    final title = _displayTitle(drama);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => AppRoutes.toPlay(
        context,
        dramaId: drama.id,
        episodeId: drama.firstEpisodeId > 0 ? drama.firstEpisodeId : null,
        episodeNo: drama.firstEpisodeNo > 0 ? drama.firstEpisodeNo : null,
        initialDrama: drama,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 3 / 4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  NetworkImageView(url: drama.coverUrl, borderRadius: 0),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.54),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 16,
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                height: 1.1,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _displayTitle(DramaModel drama) {
    final title = drama.displayTitle.trim();
    if (title == '短剧' || title == '短劇') {
      return '';
    }
    return title;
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
          tooltip: context.t('back'),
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
                    decoration: InputDecoration(
                      hintText: context.t('searchHint'),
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
                  tooltip: context.t('clear'),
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
          child: Text(
            context.t('search'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}
