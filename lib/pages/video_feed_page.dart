import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../api/drama_api.dart';
import '../core/constants/app_theme.dart';
import '../models/drama_model.dart';
import '../models/episode_model.dart';
import '../providers/drama_provider.dart';
import '../providers/favorite_provider.dart';
import '../providers/history_provider.dart';
import '../providers/like_provider.dart';
import '../utils/data_converter.dart';
import '../utils/toast_util.dart';
import '../widgets/empty_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/network_image_view.dart';
import '../widgets/player_layout.dart';

class VideoFeedPage extends StatefulWidget {
  const VideoFeedPage({super.key, this.active = true});

  final bool active;

  @override
  State<VideoFeedPage> createState() => _VideoFeedPageState();
}

class _VideoFeedPageState extends State<VideoFeedPage> {
  int _index = 0;
  bool _playing = true;
  bool _muted = false;
  double _speed = 1;
  int _progress = 45;
  PlayerSeekProgress _seekProgress = const PlayerSeekProgress.hidden();
  final PlayerSeekController _seekController = PlayerSeekController();
  Timer? _timer;
  int _watchSeconds = 0;
  bool _rewardShown = false;
  final Map<int, String> _playUrls = {};
  final Map<int, int> _playEpisodeIds = {};
  final Map<int, int> _selectedEpisodeIds = {};
  final Map<int, int> _selectedEpisodeNos = {};
  final Map<int, List<EpisodeModel>> _episodeCache = {};
  final Set<String> _loadingPlayUrls = {};
  final Set<String> _recordedHistoryKeys = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<DramaProvider>();
      if (provider.homeData.hotList.isEmpty && provider.dramas.isEmpty) {
        provider.loadInitial();
      }
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!widget.active || !_playing || !mounted) {
        return;
      }
      setState(() {
        _watchSeconds++;
        _progress = (_watchSeconds % 30) * 100 ~/ 30;
      });
      if (!_rewardShown && _watchSeconds >= 20 * 60) {
        _rewardShown = true;
        _showGoldRewardToast(context);
      }
    });
  }

  @override
  void didUpdateWidget(covariant VideoFeedPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active && !widget.active) {
      setState(() => _playing = false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  List<DramaModel> _feedItems(DramaProvider provider) {
    final list = [
      ...provider.homeData.hotList,
      ...provider.homeData.recommendList,
      ...provider.dramas,
    ];
    final deduped = <int, DramaModel>{};
    for (final item in list) {
      deduped[item.id] = item;
    }
    return deduped.values.toList();
  }

  void _ensurePlayable(DramaModel drama) {
    final episodeId = _currentEpisodeId(drama);
    final loadingKey = '${drama.id}:$episodeId';
    if (drama.id <= 0 ||
        episodeId <= 0 ||
        (_playEpisodeIds[drama.id] == episodeId &&
            _playUrls.containsKey(drama.id)) ||
        _loadingPlayUrls.contains(loadingKey)) {
      return;
    }

    _loadingPlayUrls.add(loadingKey);
    DramaApi.fetchEpisodePlay(dramaId: drama.id, episodeId: episodeId)
        .then((episode) {
          if (!mounted) {
            return;
          }
          setState(() {
            _playUrls[drama.id] = episode.playableUrl;
            _playEpisodeIds[drama.id] = episodeId;
            _loadingPlayUrls.remove(loadingKey);
          });
          _recordHistory(drama, episode);
        })
        .catchError((_) {
          if (!mounted) {
            return;
          }
          setState(() => _loadingPlayUrls.remove(loadingKey));
        });
  }

  int _currentEpisodeId(DramaModel drama) {
    return _selectedEpisodeIds[drama.id] ?? drama.firstEpisodeId;
  }

  int _currentEpisodeNo(DramaModel drama) {
    final selected = _selectedEpisodeNos[drama.id];
    if (selected != null && selected > 0) {
      return selected;
    }
    return drama.firstEpisodeNo > 0 ? drama.firstEpisodeNo : 1;
  }

  Future<List<EpisodeModel>> _loadEpisodes(DramaModel drama) async {
    final cached = _episodeCache[drama.id];
    if (cached != null) {
      return cached;
    }
    final detail = await DramaApi.fetchDetail(drama.id);
    final episodes = detail.episodes.isNotEmpty
        ? detail.episodes
        : await DramaApi.fetchEpisodes(drama.id);
    _episodeCache[drama.id] = episodes;
    return episodes;
  }

  Future<void> _selectEpisode(DramaModel drama, EpisodeModel episode) async {
    if (episode.id <= 0) {
      return;
    }
    final episodeNo = episode.episodeNo > 0 ? episode.episodeNo : 1;
    setState(() {
      _selectedEpisodeIds[drama.id] = episode.id;
      _selectedEpisodeNos[drama.id] = episodeNo;
      _progress = 0;
      _seekProgress = const PlayerSeekProgress.hidden();
      _playing = true;
    });
    try {
      final playable = await DramaApi.fetchEpisodePlay(
        dramaId: drama.id,
        episodeId: episode.id,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _playUrls[drama.id] = playable.playableUrl;
        _playEpisodeIds[drama.id] = episode.id;
      });
      _recordHistory(drama, playable.id > 0 ? playable : episode);
    } catch (_) {
      ToastUtil.show('切换剧集失败，请稍后重试');
    }
  }

  void _recordHistory(DramaModel drama, EpisodeModel episode) {
    final episodeId = episode.id > 0 ? episode.id : _currentEpisodeId(drama);
    if (!mounted || drama.id <= 0 || episodeId <= 0) {
      return;
    }
    final key = '${drama.id}:$episodeId';
    if (_recordedHistoryKeys.contains(key)) {
      return;
    }
    _recordedHistoryKeys.add(key);
    final safeEpisode = episode.id > 0
        ? episode
        : EpisodeModel(
            id: episodeId,
            dramaId: drama.id,
            episodeNo: _currentEpisodeNo(drama),
          );
    context.read<HistoryProvider>().recordWatched(
      drama: drama,
      episode: safeEpisode,
    );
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
        body: Consumer<DramaProvider>(
          builder: (context, provider, _) {
            final items = _feedItems(provider);
            if (provider.loading && items.isEmpty) {
              return const LoadingView(message: '姝ｅ湪璇诲彇鐭墽');
            }
            if (items.isEmpty) {
              return EmptyView(onRetry: () => provider.loadInitial());
            }
            return PageView.builder(
              scrollDirection: Axis.vertical,
              itemCount: items.length,
              onPageChanged: (index) {
                setState(() {
                  _index = index;
                  _progress = 0;
                  _seekProgress = const PlayerSeekProgress.hidden();
                  _playing = true;
                });
              },
              itemBuilder: (context, index) {
                final drama = items[index];
                _ensurePlayable(drama);
                return _buildFeedItem(context, drama, index == _index);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildFeedItem(
    BuildContext context,
    DramaModel drama,
    bool isCurrent,
  ) {
    final coverUrl = drama.horizontalCoverUrl.isNotEmpty
        ? drama.horizontalCoverUrl
        : drama.coverUrl;
    final bottomBarHeight = 42.0;
    final episodeTopOffset = bottomBarHeight + 54;
    final infoBottom = episodeTopOffset + 4;
    final liked = context.watch<LikeProvider>().isLiked(drama.id);
    final favorited = context.watch<FavoriteProvider>().isFavorite(drama.id);
    final currentNo = _currentEpisodeNo(drama);
    final seeking = isCurrent && _seekProgress.dragging;
    return GestureDetector(
      onTap: () {
        if (_playing) {
          setState(() => _playing = false);
        }
      },
      child: Container(
        color: Colors.black,
        child: Stack(
          children: [
            Positioned.fill(
              child: PlayerLayout(
                playUrl: _playUrls[drama.id] ?? '',
                coverUrl: coverUrl,
                title: drama.displayTitle,
                aspectRatio: 9 / 16,
                playing: _playing && widget.active && isCurrent,
                playbackSpeed: _speed,
                seekController: isCurrent ? _seekController : null,
                onSeekProgressChanged: isCurrent
                    ? (progress) {
                        if (mounted) {
                          setState(() => _seekProgress = progress);
                        }
                      }
                    : null,
                onEnded: isCurrent ? () => _playNextEpisode(drama) : null,
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black54,
                        Colors.transparent,
                        Colors.black87,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (!seeking)
              Positioned(
                left: 18,
                right: 18,
                top: MediaQuery.of(context).padding.top + 12,
                child: _VideoHeader(
                  speed: _speed,
                  muted: _muted,
                  onSpeed: (value) => setState(() => _speed = value),
                  onMuted: () {
                    setState(() => _muted = !_muted);
                    ToastUtil.show(_muted ? '静音已取消' : '静音已开启');
                  },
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
                left: 18,
                right: 18,
                bottom: infoBottom,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: _VideoText(drama: drama, episodeNo: currentNo),
                    ),
                    const SizedBox(width: 16),
                    _ActionRail(
                      liked: liked,
                      progress: _progress,
                      drama: drama,
                      favorited: favorited,
                      onLike: () => context.read<LikeProvider>().toggle(drama),
                      onFavorite: () =>
                          context.read<FavoriteProvider>().toggle(drama),
                      onComment: () => _showComments(context),
                      onShare: () => ToastUtil.show('分享海报已生成'),
                    ),
                  ],
                ),
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: bottomBarHeight,
              child: _EpisodeEntrance(
                total: drama.displayEpisodeCount,
                seekProgress: isCurrent
                    ? _seekProgress
                    : const PlayerSeekProgress.hidden(),
                seekController: isCurrent ? _seekController : null,
                onTap: () => _showEpisodes(context, drama),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showComments(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.cardBg,
      barrierColor: Colors.black54,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _CommentsSheet(),
    );
  }

  void _showEpisodes(BuildContext context, DramaModel drama) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      barrierColor: Colors.black54,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => FutureBuilder<List<EpisodeModel>>(
        future: _loadEpisodes(drama),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return SizedBox(
              height: MediaQuery.of(context).size.height * 0.34,
              child: const Center(
                child: CircularProgressIndicator(color: AppTheme.brandGold),
              ),
            );
          }
          final episodes = snapshot.data ?? const <EpisodeModel>[];
          return _EpisodeSheet(
            drama: drama,
            total: drama.displayEpisodeCount,
            episodes: episodes,
            selectedEpisodeNo: _currentEpisodeNo(drama),
            onEpisodeSelected: (episode) => _selectEpisode(drama, episode),
          );
        },
      ),
    );
  }

  Future<void> _playNextEpisode(DramaModel drama) async {
    final episodes = await _loadEpisodes(drama);
    if (!mounted || episodes.isEmpty) {
      return;
    }
    final currentId = _currentEpisodeId(drama);
    var index = episodes.indexWhere((episode) => episode.id == currentId);
    if (index < 0) {
      final currentNo = _currentEpisodeNo(drama);
      index = episodes.indexWhere((episode) => episode.episodeNo == currentNo);
    }
    final nextIndex = index + 1;
    if (nextIndex <= 0 || nextIndex >= episodes.length) {
      return;
    }
    await _selectEpisode(drama, episodes[nextIndex]);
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
}

class _VideoHeader extends StatelessWidget {
  const _VideoHeader({
    required this.speed,
    required this.muted,
    required this.onSpeed,
    required this.onMuted,
  });

  final double speed;
  final bool muted;
  final ValueChanged<double> onSpeed;
  final VoidCallback onMuted;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Spacer(),
        PopupMenuButton<double>(
          tooltip: '倍速',
          color: AppTheme.cardBg,
          onSelected: onSpeed,
          itemBuilder: (context) => [1.0, 1.5, 2.0]
              .map(
                (item) => PopupMenuItem<double>(
                  value: item,
                  child: Text(
                    '${item}x',
                    style: TextStyle(
                      color: speed == item
                          ? AppTheme.brandGold
                          : AppTheme.textSecondary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              )
              .toList(),
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white12),
            ),
            child: const Icon(
              Icons.speed_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
        const SizedBox(width: 10),
        IconButton.filled(
          style: IconButton.styleFrom(
            backgroundColor: Colors.white.withValues(alpha: 0.12),
          ),
          onPressed: onMuted,
          icon: Icon(muted ? Icons.volume_off : Icons.volume_up, size: 18),
        ),
      ],
    );
  }
}

class _EpisodeEntrance extends StatelessWidget {
  const _EpisodeEntrance({
    required this.total,
    required this.seekProgress,
    required this.seekController,
    required this.onTap,
  });

  final int total;
  final PlayerSeekProgress seekProgress;
  final PlayerSeekController? seekController;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dragging = seekProgress.dragging;
    return SizedBox(
      height: dragging ? 32 : 54,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!dragging)
            Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.34),
                    border: Border(
                      top: BorderSide(
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x66000000),
                        blurRadius: 18,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.playlist_play,
                        color: AppTheme.brandGold,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        '全集播放',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$total集',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.keyboard_arrow_up,
                        color: Colors.white,
                        size: 20,
                      ),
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

class _EpisodeSheet extends StatefulWidget {
  const _EpisodeSheet({
    required this.drama,
    required this.total,
    required this.episodes,
    required this.selectedEpisodeNo,
    required this.onEpisodeSelected,
  });

  final DramaModel drama;
  final int total;
  final List<EpisodeModel> episodes;
  final int selectedEpisodeNo;
  final Future<void> Function(EpisodeModel episode) onEpisodeSelected;

  @override
  State<_EpisodeSheet> createState() => _EpisodeSheetState();
}

class _EpisodeSheetState extends State<_EpisodeSheet> {
  int _selectedRange = 0;

  List<(int, int)> get _ranges {
    final ranges = <(int, int)>[];
    for (var start = 1; start <= widget.total; start += 30) {
      final end = (start + 29).clamp(1, widget.total);
      ranges.add((start, end));
    }
    return ranges;
  }

  @override
  Widget build(BuildContext context) {
    final ranges = _ranges;
    final range = ranges[_selectedRange];
    final episodes = widget.episodes
        .where((episode) {
          final episodeNo = episode.episodeNo;
          return episodeNo >= range.$1 && episodeNo <= range.$2;
        })
        .toList(growable: false);
    final visibleEpisodes = episodes.isNotEmpty
        ? episodes
        : List<EpisodeModel>.generate(
            range.$2 - range.$1 + 1,
            (index) => EpisodeModel(episodeNo: range.$1 + index),
          );
    return SafeArea(
      top: false,
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.34,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 54,
                          height: 72,
                          child: NetworkImageView(
                            url: widget.drama.coverUrl,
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
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    widget.drama.displayTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xFF111827),
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right,
                                  color: Color(0xFF111827),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '已完结 共${widget.total}集',
                              style: const TextStyle(
                                color: Color(0xFF8B8B8B),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    '选集',
                    style: TextStyle(
                      color: Color(0xFF111827),
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      for (var i = 0; i < ranges.length; i++) ...[
                        GestureDetector(
                          onTap: () => setState(() => _selectedRange = i),
                          child: Text(
                            '${ranges[i].$1}-${ranges[i].$2}',
                            style: TextStyle(
                              color: i == _selectedRange
                                  ? const Color(0xFF111827)
                                  : const Color(0xFF9CA3AF),
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        if (i != ranges.length - 1) const SizedBox(width: 28),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: visibleEpisodes.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 6,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          mainAxisExtent: 56,
                        ),
                    itemBuilder: (context, index) {
                      final episode = visibleEpisodes[index];
                      final episodeNo = episode.episodeNo > 0
                          ? episode.episodeNo
                          : range.$1 + index;
                      final selected = episodeNo == widget.selectedEpisodeNo;
                      return GestureDetector(
                        onTap: () async {
                          if (episode.id <= 0) {
                            return;
                          }
                          Navigator.pop(context);
                          await widget.onEpisodeSelected(episode);
                        },
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(0xFFFFF2DF)
                                : const Color(0xFFF4F4F5),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Text(
                            '$episodeNo',
                            style: TextStyle(
                              color: selected
                                  ? const Color(0xFFFF8A00)
                                  : const Color(0xFF27272A),
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VideoText extends StatelessWidget {
  const _VideoText({required this.drama, required this.episodeNo});

  final DramaModel drama;
  final int episodeNo;

  @override
  Widget build(BuildContext context) {
    final subtitle = drama.summary.isNotEmpty
        ? drama.summary
        : '上下滑动切换短剧，点击暂停或继续播放。';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                drama.displayTitle,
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
        const SizedBox(height: 8),
        Text(
          '第$episodeNo集 $subtitle',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppTheme.textSecondary, height: 1.35),
        ),
      ],
    );
  }
}

class _ActionRail extends StatelessWidget {
  const _ActionRail({
    required this.liked,
    required this.progress,
    required this.drama,
    required this.favorited,
    required this.onLike,
    required this.onFavorite,
    required this.onComment,
    required this.onShare,
  });

  final bool liked;
  final int progress;
  final DramaModel drama;
  final bool favorited;
  final VoidCallback onLike;
  final VoidCallback onFavorite;
  final VoidCallback onComment;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 52,
          height: 52,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: progress / 100,
                color: AppTheme.brandGold,
                backgroundColor: AppTheme.border,
                strokeWidth: 3,
              ),
              const Icon(
                Icons.workspace_premium,
                color: AppTheme.brandGold,
                size: 20,
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          '+10',
          style: TextStyle(
            color: AppTheme.brandGold,
            fontSize: 10,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 22),
        _RailButton(
          icon: liked ? Icons.favorite : Icons.favorite_border,
          label: DataConverter.countText(
            drama.heatScore > 0 ? drama.heatScore : 45000,
          ),
          active: liked,
          onTap: onLike,
        ),
        _RailButton(
          icon: Icons.mode_comment_outlined,
          label: '评论',
          onTap: onComment,
        ),
        _RailButton(
          icon: favorited ? Icons.star : Icons.star_border,
          label: '收藏',
          active: favorited,
          onTap: onFavorite,
        ),
        _RailButton(icon: Icons.share_outlined, label: '转发', onTap: onShare),
      ],
    );
  }
}

class _RailButton extends StatelessWidget {
  const _RailButton({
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
      padding: const EdgeInsets.only(top: 16),
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: active
                    ? AppTheme.brandRed
                    : Colors.black.withValues(alpha: 0.62),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white12),
              ),
              child: Icon(icon, color: Colors.white),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommentsSheet extends StatelessWidget {
  const _CommentsSheet();

  @override
  Widget build(BuildContext context) {
    final comments = const [
      ('苏晴全球后援会', '这个反转太绝了，已经开始等下一集。'),
      ('RWA-Holder-392', '边看边拿贡献值，这个玩法很上头。'),
      ('FlashDrama用户', '求更新，今晚必须追完。'),
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Text(
                  '社区热评',
                  style: TextStyle(
                    color: AppTheme.brandGold,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.keyboard_arrow_down,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
            ...comments.map(
              (item) => Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '@${item.$1}',
                      style: const TextStyle(
                        color: AppTheme.brandGold,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item.$2,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Expanded(
                  child: TextField(
                    decoration: InputDecoration(hintText: '参与讨论，赢贡献值奖励'),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ToastUtil.show('发送成功，贡献值 +2');
                  },
                  child: const Text('发表'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
