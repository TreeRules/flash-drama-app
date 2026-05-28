import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/constants/app_theme.dart';
import '../models/episode_model.dart';
import '../providers/favorite_provider.dart';
import '../providers/history_provider.dart';
import '../providers/like_provider.dart';
import '../providers/player_provider.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/empty_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/network_image_view.dart';
import '../widgets/player_layout.dart';

class PlayPageArgs {
  const PlayPageArgs({required this.dramaId, this.episodeId});

  final int dramaId;
  final int? episodeId;
}

class PlayPage extends StatefulWidget {
  const PlayPage({super.key, required this.args});

  final PlayPageArgs args;

  @override
  State<PlayPage> createState() => _PlayPageState();
}

class _PlayPageState extends State<PlayPage> {
  bool _playing = true;
  PlayerSeekProgress _seekProgress = const PlayerSeekProgress.hidden();
  final PlayerSeekController _seekController = PlayerSeekController();
  PageController? _episodePageController;
  int _episodePageCount = 0;
  Timer? _watchTimer;
  int _watchSeconds = 0;
  bool _rewardShown = false;

  @override
  void dispose() {
    _watchTimer?.cancel();
    _episodePageController?.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _watchTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_playing || !mounted) {
        return;
      }
      _watchSeconds++;
      if (!_rewardShown && _watchSeconds >= 20 * 60) {
        _rewardShown = true;
        _showGoldRewardToast(context);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (widget.args.dramaId <= 0) {
        return;
      }
      final playerProvider = context.read<PlayerProvider>();
      await playerProvider.loadDrama(
        dramaId: widget.args.dramaId,
        episodeId: widget.args.episodeId,
      );
      if (!mounted) {
        return;
      }
      await context.read<HistoryProvider>().recordWatched(
        drama: playerProvider.drama,
        episode: playerProvider.currentEpisode,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.black,
      ),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Consumer<PlayerProvider>(
          builder: (context, provider, _) {
            if (provider.loading && provider.drama == null) {
              return const Scaffold(
                appBar: AppTopBar(title: '播放'),
                body: LoadingView(message: '正在读取播放信息'),
              );
            }
            final drama = provider.drama;
            if (drama == null) {
              return Scaffold(
                appBar: const AppTopBar(title: '播放'),
                body: EmptyView(
                  title: '未找到短剧',
                  subtitle: '请检查跳转参数 dramaId 或详情接口返回数据',
                  onRetry: () => context.read<PlayerProvider>().loadDrama(
                    dramaId: widget.args.dramaId,
                    episodeId: widget.args.episodeId,
                  ),
                ),
              );
            }
            final current = provider.currentEpisode;
            final total = provider.episodes.isNotEmpty
                ? provider.episodes.length
                : drama.displayEpisodeCount;
            final currentIndex = provider.episodes.indexWhere(
              (item) => item.id == current?.id,
            );
            final currentNo = current?.episodeNo == 0
                ? (currentIndex < 0 ? 1 : currentIndex + 1)
                : current?.episodeNo ?? 1;
            final safeCurrentIndex = currentIndex < 0 ? 0 : currentIndex;
            final liked = context.watch<LikeProvider>().isLiked(drama.id);
            final favorited = context.watch<FavoriteProvider>().isFavorite(
              drama.id,
            );
            _ensureEpisodePageController(
              initialPage: safeCurrentIndex,
              pageCount: provider.episodes.isEmpty
                  ? 1
                  : provider.episodes.length,
            );
            return PageView.builder(
              controller: _episodePageController,
              scrollDirection: Axis.vertical,
              itemCount: provider.episodes.isEmpty
                  ? 1
                  : provider.episodes.length,
              onPageChanged: (index) => _selectEpisodeByIndex(provider, index),
              itemBuilder: (context, index) {
                final episode = provider.episodes.isEmpty
                    ? current
                    : provider.episodes[index];
                final episodeNo = episode?.episodeNo == 0
                    ? index + 1
                    : episode?.episodeNo ?? currentNo;
                final isCurrent = index == safeCurrentIndex;
                return _buildEpisodePage(
                  context: context,
                  provider: provider,
                  episode: episode,
                  currentNo: episodeNo,
                  total: total,
                  liked: liked,
                  favorited: favorited,
                  isCurrent: isCurrent,
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildEpisodePage({
    required BuildContext context,
    required PlayerProvider provider,
    required EpisodeModel? episode,
    required int currentNo,
    required int total,
    required bool liked,
    required bool favorited,
    required bool isCurrent,
  }) {
    final drama = provider.drama!;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final selectorBottom = bottomInset + 8;
    final playUrl = isCurrent
        ? provider.currentPlayUrl
        : episode?.playableUrl ?? '';
    final seeking = isCurrent && _seekProgress.dragging;
    return GestureDetector(
      onTap: () {
        if (_playing) {
          setState(() => _playing = false);
        }
      },
      child: Stack(
        children: [
          Positioned.fill(
            child: PlayerLayout(
              playUrl: playUrl,
              coverUrl: episode?.coverUrl.isNotEmpty == true
                  ? episode!.coverUrl
                  : drama.coverUrl,
              title: episode?.displayTitle ?? drama.displayTitle,
              aspectRatio: 9 / 16,
              playing: isCurrent && _playing,
              seekController: isCurrent ? _seekController : null,
              onSeekProgressChanged: isCurrent
                  ? (progress) {
                      if (mounted) {
                        setState(() => _seekProgress = progress);
                      }
                    }
                  : null,
              onEnded: isCurrent ? () => _playNextEpisode(provider) : null,
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.30),
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.54),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (!seeking)
            Positioned(
              left: 12,
              right: 12,
              top: MediaQuery.of(context).padding.top + 6,
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => AppRoutes.back(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  Expanded(
                    child: Text(
                      '第$currentNo集',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (!_playing && isCurrent && !seeking)
            Center(
              child: GestureDetector(
                onTap: () => setState(() => _playing = true),
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.28),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.72),
                      width: 1.4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.26),
                        blurRadius: 18,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 42,
                  ),
                ),
              ),
            ),
          if (!seeking)
            Positioned(
              right: 14,
              bottom: selectorBottom + 78,
              child: _PlayerActionRail(
                liked: liked,
                favorited: favorited,
                onLike: () => context.read<LikeProvider>().toggle(drama),
                onComment: () => _showQuickMessage('评论功能开发中'),
                onFavorite: () =>
                    context.read<FavoriteProvider>().toggle(drama),
                onShare: () => _showQuickMessage('分享海报已生成'),
              ),
            ),
          if (!seeking)
            Positioned(
              left: 16,
              right: 88,
              bottom: selectorBottom + 66,
              child: _PlayerText(
                title: drama.displayTitle,
                subtitle: drama.summary,
              ),
            ),
          Positioned(
            left: 10,
            right: 10,
            bottom: selectorBottom,
            child: _EpisodeSelectorBar(
              title: drama.displayTitle,
              currentNo: currentNo,
              total: total,
              seekProgress: isCurrent
                  ? _seekProgress
                  : const PlayerSeekProgress.hidden(),
              seekController: isCurrent ? _seekController : null,
              onTap: () => _showEpisodeSheet(context, provider),
            ),
          ),
        ],
      ),
    );
  }

  void _showQuickMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(milliseconds: 900),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _ensureEpisodePageController({
    required int initialPage,
    required int pageCount,
  }) {
    if (_episodePageController != null && _episodePageCount == pageCount) {
      return;
    }
    _episodePageController?.dispose();
    _episodePageCount = pageCount;
    _episodePageController = PageController(initialPage: initialPage);
  }

  Future<void> _selectEpisodeByIndex(PlayerProvider provider, int index) async {
    final episodes = provider.episodes;
    if (index < 0 || index >= episodes.length) {
      return;
    }
    await provider.selectEpisode(episodes[index]);
    if (!mounted) {
      return;
    }
    setState(() {
      _seekProgress = const PlayerSeekProgress.hidden();
      _playing = true;
    });
    await context.read<HistoryProvider>().recordWatched(
      drama: provider.drama,
      episode: provider.currentEpisode,
    );
  }

  Future<void> _playNextEpisode(PlayerProvider provider) async {
    final episodes = provider.episodes;
    final current = provider.currentEpisode;
    final index = episodes.indexWhere((episode) => episode.id == current?.id);
    final nextIndex = index + 1;
    if (nextIndex <= 0 || nextIndex >= episodes.length) {
      return;
    }
    await _episodePageController?.animateToPage(
      nextIndex,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
    await _selectEpisodeByIndex(provider, nextIndex);
  }

  void _showGoldRewardToast(BuildContext context) {
    final overlay = Overlay.of(context);
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).padding.top + 14,
        left: 22,
        right: 22,
        child: _GoldRewardBanner(onClose: () => entry.remove()),
      ),
    );
    overlay.insert(entry);
    Future.delayed(const Duration(seconds: 3), () {
      if (entry.mounted) {
        entry.remove();
      }
    });
  }

  void _showEpisodeSheet(BuildContext context, PlayerProvider provider) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      barrierColor: Colors.black54,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        final drama = provider.drama;
        final episodes = provider.episodes;
        return SafeArea(
          top: false,
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.34,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        width: 46,
                        height: 62,
                        child: NetworkImageView(
                          url: drama?.coverUrl ?? '',
                          borderRadius: 0,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            drama?.displayTitle ?? '选集',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF111827),
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '已完结 共${episodes.length}集',
                            style: const TextStyle(
                              color: Color(0xFF8B8B8B),
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Color(0xFF111827)),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  '选集',
                  style: TextStyle(
                    color: Color(0xFF111827),
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                if (episodes.isEmpty)
                  const EmptyView(
                    title: '暂无剧集',
                    subtitle: '后端返回 episodes 后会显示选集',
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: episodes.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 6,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          mainAxisExtent: 50,
                        ),
                    itemBuilder: (context, index) {
                      final episode = episodes[index];
                      final selected =
                          provider.currentEpisode?.id == episode.id;
                      final episodeNo = episode.episodeNo == 0
                          ? index + 1
                          : episode.episodeNo;
                      return _EpisodeButton(
                        text: '$episodeNo',
                        selected: selected,
                        onTap: () async {
                          Navigator.pop(sheetContext);
                          await _episodePageController?.animateToPage(
                            index,
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutCubic,
                          );
                          await _selectEpisodeByIndex(provider, index);
                        },
                      );
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PlayerText extends StatelessWidget {
  const _PlayerText({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: AppTheme.brandGold.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(5),
              ),
              child: const Text(
                'Watch to Earn',
                style: TextStyle(
                  color: AppTheme.brandGold,
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
        if (subtitle.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppTheme.textSecondary, height: 1.35),
          ),
        ],
      ],
    );
  }
}

class _PlayerActionRail extends StatelessWidget {
  const _PlayerActionRail({
    required this.liked,
    required this.favorited,
    required this.onLike,
    required this.onComment,
    required this.onFavorite,
    required this.onShare,
  });

  final bool liked;
  final bool favorited;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onFavorite;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _PlayerActionButton(
          icon: liked ? Icons.favorite : Icons.favorite_border,
          label: '点赞',
          active: liked,
          onTap: onLike,
        ),
        _PlayerActionButton(
          icon: Icons.mode_comment_outlined,
          label: '评论',
          onTap: onComment,
        ),
        _PlayerActionButton(
          icon: favorited ? Icons.star : Icons.star_border,
          label: '收藏',
          active: favorited,
          onTap: onFavorite,
        ),
        _PlayerActionButton(
          icon: Icons.share_rounded,
          label: '转发',
          onTap: onShare,
        ),
      ],
    );
  }
}

class _PlayerActionButton extends StatelessWidget {
  const _PlayerActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.34),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white24),
                boxShadow: const [
                  BoxShadow(color: Color(0x55000000), blurRadius: 12),
                ],
              ),
              child: Icon(
                icon,
                color: active ? AppTheme.brandGold : Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EpisodeSelectorBar extends StatelessWidget {
  const _EpisodeSelectorBar({
    required this.title,
    required this.currentNo,
    required this.total,
    required this.seekProgress,
    required this.seekController,
    required this.onTap,
  });

  final String title;
  final int currentNo;
  final int total;
  final PlayerSeekProgress seekProgress;
  final PlayerSeekController? seekController;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dragging = seekProgress.dragging;
    return SizedBox(
      height: dragging ? 32 : 50,
      child: Stack(
        fit: StackFit.expand,
      children: [
        if (!dragging)
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white24),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '$title  第$currentNo集 / 全$total集',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const Icon(Icons.keyboard_arrow_up, color: Colors.white),
                ],
              ),
            ),
        Positioned.fill(
          child: PlayerSeekBar(
            progress: seekProgress,
            seekController: seekController,
            onTap: onTap,
            height: 4,
          ),
        ),
      ],
      ),
    );
  }
}

class _GoldRewardBanner extends StatelessWidget {
  const _GoldRewardBanner({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        onTap: onClose,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFF1B8), Color(0xFFE0A83E)],
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFFFE59A), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: AppTheme.brandGold.withValues(alpha: 0.38),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Text(
            '恭喜获得 10 贡献值！可兑换闪燃币',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF4B2B05),
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

class _EpisodeButton extends StatelessWidget {
  const _EpisodeButton({
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFF2DF) : const Color(0xFFF4F4F5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: selected ? const Color(0xFFFF8A00) : const Color(0xFF27272A),
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}
