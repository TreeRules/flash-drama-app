import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/drama_api.dart';
import '../core/app_routes.dart';
import '../core/constants/app_theme.dart';
import '../models/drama_model.dart';
import '../providers/favorite_provider.dart';
import '../utils/data_converter.dart';
import '../utils/toast_util.dart';
import '../widgets/empty_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/network_image_view.dart';
import '../widgets/app_top_bar.dart';

class DramaDetailPageArgs {
  const DramaDetailPageArgs({required this.dramaId, this.initialDrama});

  final int dramaId;
  final DramaModel? initialDrama;
}

class DramaDetailPage extends StatefulWidget {
  const DramaDetailPage({super.key, required this.args});

  final DramaDetailPageArgs args;

  @override
  State<DramaDetailPage> createState() => _DramaDetailPageState();
}

class _DramaDetailPageState extends State<DramaDetailPage> {
  DramaModel? _drama;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _drama = widget.args.initialDrama;
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (widget.args.dramaId <= 0) {
      setState(() => _loading = false);
      return;
    }
    try {
      final detail = await DramaApi.fetchDetail(widget.args.dramaId);
      final episodes = detail.episodes.isNotEmpty
          ? detail.episodes
          : await DramaApi.fetchEpisodes(widget.args.dramaId);
      if (!mounted) {
        return;
      }
      setState(() {
        _drama = detail.copyWith(episodes: episodes);
        _loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final drama = _drama;
    if (_loading && drama == null) {
      return const Scaffold(
        appBar: AppTopBar(title: '详情'),
        body: LoadingView(message: '正在读取详情'),
      );
    }
    if (drama == null) {
      return Scaffold(
        appBar: const AppTopBar(title: '详情'),
        body: EmptyView(
          title: '详情不存在',
          subtitle: '请检查 dramaId 或详情接口字段',
          onRetry: _load,
        ),
      );
    }
    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      appBar: AppTopBar(
        title: '详情',
        actions: [
          IconButton(
            tooltip: 'Language',
            onPressed: () => ToastUtil.show('瀛楀箷 / 璇█璁剧疆'),
            icon: const Icon(Icons.language),
          ),
          IconButton(
            tooltip: 'Share',
            onPressed: () => ToastUtil.show('鍒嗕韩鎴愬姛'),
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _HeroHeader(drama: drama)),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 110),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _Summary(drama: drama),
                const SizedBox(height: 22),
                _EpisodeGrid(drama: drama),
                const SizedBox(height: 22),
                _HolderCard(drama: drama),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({required this.drama});

  final DramaModel drama;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 456,
      child: Stack(
        fit: StackFit.expand,
        children: [
          NetworkImageView(
            url: drama.horizontalCoverUrl.isNotEmpty
                ? drama.horizontalCoverUrl
                : drama.coverUrl,
            borderRadius: 0,
            fit: BoxFit.cover,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black26, Colors.transparent, AppTheme.darkBg],
                stops: [0, 0.42, 1],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black.withValues(alpha: 0.42),
                    ),
                    onPressed: () => ToastUtil.show('字幕 / 语言设置'),
                    icon: const Icon(Icons.language),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black.withValues(alpha: 0.42),
                    ),
                    onPressed: () => ToastUtil.show('分享成功'),
                    icon: const Icon(Icons.share_outlined),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 18,
            right: 18,
            bottom: 28,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '《${drama.displayTitle}》',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.star, color: AppTheme.brandGold, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      drama.score > 0
                          ? '${drama.score.toStringAsFixed(1)} Rating'
                          : '9.8 Rating',
                      style: const TextStyle(
                        color: AppTheme.brandGold,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        '#热播 · ${DataConverter.countText(drama.playCount > 0 ? drama.playCount : 2500000)} Views',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFE5C591), Color(0xFFB98237)],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.18),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: const Color(0xFF2D1E18),
                          ),
                          onPressed: () =>
                              AppRoutes.toPlay(context, dramaId: drama.id),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text('Play Now'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Consumer<FavoriteProvider>(
                      builder: (context, provider, _) {
                        final selected = provider.isFavorite(drama.id);
                        return SizedBox(
                          width: 48,
                          height: 48,
                          child: IconButton.filled(
                            style: IconButton.styleFrom(
                              backgroundColor: selected
                                  ? AppTheme.success.withValues(alpha: 0.18)
                                  : Colors.white.withValues(alpha: 0.12),
                              foregroundColor: selected
                                  ? AppTheme.success
                                  : Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () => provider.toggle(drama),
                            icon: Icon(selected ? Icons.check : Icons.add),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.drama});

  final DramaModel drama;

  @override
  Widget build(BuildContext context) {
    return Text(
      drama.summary.isNotEmpty
          ? drama.summary
          : '后端详情接口返回简介后会展示完整剧情介绍。这里保留 Read More 入口，适合承接原型中的详情展开。',
      style: const TextStyle(
        color: AppTheme.textSecondary,
        height: 1.55,
        fontSize: 13,
      ),
    );
  }
}

class _EpisodeGrid extends StatelessWidget {
  const _EpisodeGrid({required this.drama});

  final DramaModel drama;

  @override
  Widget build(BuildContext context) {
    final episodes = drama.episodes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Episodes (${episodes.length})',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
            const Spacer(),
            const Text(
              'Sort by: Newest',
              style: TextStyle(
                color: AppTheme.textDim,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (episodes.isEmpty)
          const EmptyView(title: '暂无剧集', subtitle: '后端返回真实剧集后会显示选集')
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: episodes.length.clamp(0, 30).toInt(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
            ),
            itemBuilder: (context, index) {
              final episode = episodes[index];
              final selected = index == 0;
              final locked =
                  index >=
                  (drama.freeEpisodeCount == 0 ? 2 : drama.freeEpisodeCount);
              return GestureDetector(
                onTap: () => AppRoutes.toPlay(
                  context,
                  dramaId: drama.id,
                  episodeId: episode.id,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: selected ? AppTheme.flameGradient : null,
                    color: selected ? null : AppTheme.cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected ? Colors.transparent : AppTheme.border,
                    ),
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Text(
                          '${episode.episodeNo == 0 ? index + 1 : episode.episodeNo}',
                          style: TextStyle(
                            color: selected
                                ? Colors.white
                                : AppTheme.textSecondary,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      if (locked)
                        const Positioned(
                          top: 4,
                          right: 4,
                          child: Icon(
                            Icons.lock,
                            color: AppTheme.brandGold,
                            size: 12,
                          ),
                        ),
                      if (index == 0)
                        const Positioned(
                          top: -1,
                          right: -1,
                          child: _MiniTag(text: 'Hot'),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _HolderCard extends StatelessWidget {
  const _HolderCard({required this.drama});

  final DramaModel drama;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.brandGold.withValues(alpha: 0.32)),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Holder Exclusive',
                  style: TextStyle(
                    color: AppTheme.brandGold,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  '持有 100 FlashCoins 解锁全集和免广告权益',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: () => ToastUtil.show('进入钱包中心'),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.brandGold,
              foregroundColor: AppTheme.darkBg,
            ),
            child: const Text('Buy Coin'),
          ),
        ],
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  const _MiniTag({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: AppTheme.brandGold,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppTheme.darkBg,
          fontSize: 7,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
