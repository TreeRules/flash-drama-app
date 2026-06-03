import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../api/drama_api.dart';
import '../core/app_routes.dart';
import '../core/constants/app_theme.dart';
import '../l10n/app_text.dart';
import '../models/drama_model.dart';
import '../models/episode_model.dart';
import '../providers/drama_provider.dart';
import '../providers/favorite_provider.dart';
import '../providers/history_provider.dart';
import '../providers/like_provider.dart';
import '../utils/toast_util.dart';
import '../widgets/empty_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/player_layout.dart';

class VideoFeedPage extends StatefulWidget {
  const VideoFeedPage({super.key, this.active = true});

  final bool active;

  @override
  State<VideoFeedPage> createState() => _VideoFeedPageState();
}

class _VideoFeedPageState extends State<VideoFeedPage> {
  static const Duration _playUrlMaxAge = Duration(minutes: 8);

  int _index = 0;
  bool _playing = true;
  double _speed = 1;
  int _progress = 45;
  bool _seekDragLocked = false;
  final ValueNotifier<PlayerSeekProgress> _seekProgressNotifier =
      ValueNotifier<PlayerSeekProgress>(const PlayerSeekProgress.hidden());
  final PlayerSeekController _seekController = PlayerSeekController();
  Timer? _timer;
  int _watchSeconds = 0;
  bool _rewardShown = false;
  final Map<int, String> _playUrls = {};
  final Map<int, int> _playEpisodeIds = {};
  final Map<String, DateTime> _playUrlFetchedAt = {};
  final Map<String, int> _playUrlRetryCounts = {};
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
    _seekProgressNotifier.dispose();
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

  void _ensurePlayable(
    DramaModel drama, {
    bool forceRefresh = false,
    bool recordHistory = true,
  }) {
    final episodeId = _currentEpisodeId(drama);
    final loadingKey = '${drama.id}:$episodeId';
    final hasFreshCachedUrl =
        _playEpisodeIds[drama.id] == episodeId &&
        _playUrls.containsKey(drama.id) &&
        !_isPlayUrlStale(loadingKey);
    if (drama.id <= 0 ||
        episodeId <= 0 ||
        _loadingPlayUrls.contains(loadingKey)) {
      return;
    }
    if (!forceRefresh && hasFreshCachedUrl) {
      if (recordHistory) {
        _recordHistory(
          drama,
          EpisodeModel(
            id: episodeId,
            dramaId: drama.id,
            episodeNo: _currentEpisodeNo(drama),
            playUrl: _playUrls[drama.id] ?? '',
          ),
        );
      }
      return;
    }

    _loadingPlayUrls.add(loadingKey);
    DramaApi.fetchEpisodePlay(dramaId: drama.id, episodeId: episodeId)
        .then((episode) {
          if (!mounted) {
            return;
          }
          if (_currentEpisodeId(drama) != episodeId) {
            setState(() => _loadingPlayUrls.remove(loadingKey));
            return;
          }
          setState(() {
            _playUrls[drama.id] = episode.playableUrl;
            _playEpisodeIds[drama.id] = episodeId;
            _playUrlFetchedAt[loadingKey] = DateTime.now();
            _loadingPlayUrls.remove(loadingKey);
          });
          if (recordHistory) {
            _recordHistory(drama, episode);
          }
        })
        .catchError((_) {
          if (!mounted) {
            return;
          }
          setState(() => _loadingPlayUrls.remove(loadingKey));
        });
  }

  bool _isPlayUrlStale(String key) {
    final fetchedAt = _playUrlFetchedAt[key];
    return fetchedAt == null ||
        DateTime.now().difference(fetchedAt) > _playUrlMaxAge;
  }

  void _refreshPlayableAfterError(DramaModel drama) {
    final episodeId = _currentEpisodeId(drama);
    if (drama.id <= 0 || episodeId <= 0) {
      return;
    }
    final key = '${drama.id}:$episodeId';
    final retryCount = _playUrlRetryCounts[key] ?? 0;
    if (retryCount >= 2 || _loadingPlayUrls.contains(key)) {
      return;
    }
    _playUrlRetryCounts[key] = retryCount + 1;
    setState(() {
      _playUrls.remove(drama.id);
      _playEpisodeIds.remove(drama.id);
      _playUrlFetchedAt.remove(key);
    });
    _ensurePlayable(drama, forceRefresh: true);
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
      _playing = true;
    });
    _seekProgressNotifier.value = const PlayerSeekProgress.hidden();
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
      ToastUtil.show(AppText.cached('switchEpisodeFailed'));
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
              return LoadingView(message: context.t('loadingDramas'));
            }
            if (items.isEmpty) {
              return EmptyView(onRetry: () => provider.loadInitial());
            }
            if (_index >= 0 && _index < items.length) {
              for (final offset in const [0, 1, 2, -1]) {
                final preloadIndex = _index + offset;
                if (preloadIndex < 0 || preloadIndex >= items.length) {
                  continue;
                }
                _ensurePlayable(
                  items[preloadIndex],
                  recordHistory: offset == 0,
                );
              }
            }
            return PageView.builder(
              physics: _seekDragLocked
                  ? const NeverScrollableScrollPhysics()
                  : const PageScrollPhysics(),
              scrollDirection: Axis.vertical,
              itemCount: items.length,
              onPageChanged: (index) {
                setState(() {
                  _index = index;
                  _progress = 0;
                  _seekDragLocked = false;
                  _playing = true;
                });
                _seekProgressNotifier.value = const PlayerSeekProgress.hidden();
              },
              itemBuilder: (context, index) {
                final drama = items[index];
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
    const bottomBarHeight = 62.0;
    final episodeTopOffset = bottomBarHeight + 54;
    final infoBottom = episodeTopOffset + 4;
    final liked = context.watch<LikeProvider>().isLiked(drama.id);
    final favorited = context.watch<FavoriteProvider>().isFavorite(drama.id);
    final currentNo = _currentEpisodeNo(drama);
    final seeking = isCurrent && _seekDragLocked;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _playing = !_playing),
      child: Container(
        color: Colors.black,
        child: Stack(
          children: [
            Positioned.fill(
              child: PlayerLayout(
                playUrl: isCurrent ? _playUrls[drama.id] ?? '' : '',
                coverUrl: coverUrl,
                title: drama.displayTitle,
                aspectRatio: 9 / 16,
                playing: _playing && widget.active && isCurrent,
                playbackSpeed: _speed,
                seekController: isCurrent ? _seekController : null,
                onSeekProgressChanged: isCurrent
                    ? (progress) => _seekProgressNotifier.value = progress
                    : null,
                onEnded: isCurrent
                    ? () => _handleFeedEpisodeEnded(drama)
                    : null,
                onError: isCurrent
                    ? (_) => _refreshPlayableAfterError(drama)
                    : null,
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
                  onSpeed: (value) => setState(() => _speed = value),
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
                    ),
                  ],
                ),
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: bottomBarHeight,
              child: ValueListenableBuilder<PlayerSeekProgress>(
                valueListenable: _seekProgressNotifier,
                builder: (context, seekProgress, _) {
                  return _EpisodeEntrance(
                    total: drama.displayEpisodeCount,
                    seekProgress: isCurrent
                        ? seekProgress
                        : const PlayerSeekProgress.hidden(),
                    seekController: isCurrent ? _seekController : null,
                    onDragStateChanged: _setSeekDragLocked,
                    onTap: () => _openPlayPage(
                      drama,
                      episodeId: _currentEpisodeId(drama),
                    ),
                  );
                },
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: bottomBarHeight + 44,
              child: ValueListenableBuilder<PlayerSeekProgress>(
                valueListenable: _seekProgressNotifier,
                builder: (context, seekProgress, _) {
                  final countdown = isCurrent
                      ? _autoPlayCountdownSeconds(drama, seekProgress)
                      : null;
                  if (countdown == null || seeking) {
                    return const SizedBox.shrink();
                  }
                  return _AutoPlayCountdown(seconds: countdown);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _setSeekDragLocked(bool locked) {
    if (!mounted || _seekDragLocked == locked) {
      return;
    }
    setState(() => _seekDragLocked = locked);
  }

  bool _isFirstEpisode(DramaModel drama) {
    final currentId = _currentEpisodeId(drama);
    if (drama.firstEpisodeId > 0 && currentId == drama.firstEpisodeId) {
      return true;
    }
    return _currentEpisodeNo(drama) == 1;
  }

  int? _autoPlayCountdownSeconds(
    DramaModel drama,
    PlayerSeekProgress progress,
  ) {
    if (!_isFirstEpisode(drama) ||
        !progress.visible ||
        progress.dragging ||
        progress.duration <= Duration.zero) {
      return null;
    }
    final remainingMs =
        progress.duration.inMilliseconds - progress.position.inMilliseconds;
    if (remainingMs <= 0 || remainingMs > 5000) {
      return null;
    }
    final seconds = (remainingMs + 999) ~/ 1000;
    if (seconds < 1) {
      return 1;
    }
    if (seconds > 5) {
      return 5;
    }
    return seconds;
  }

  Future<void> _openPlayPage(
    DramaModel drama, {
    int? episodeId,
    int? episodeNo,
  }) async {
    if (!mounted || drama.id <= 0) {
      return;
    }
    setState(() => _playing = false);
    await AppRoutes.toPlay<void>(
      context,
      dramaId: drama.id,
      episodeId: episodeId,
      episodeNo: episodeNo,
      initialDrama: drama,
      initialPlayUrl: _playUrls[drama.id] ?? '',
    );
    if (mounted && widget.active) {
      _restartFirstEpisode(drama);
    }
  }

  void _restartFirstEpisode(DramaModel drama) {
    setState(() {
      _selectedEpisodeIds.remove(drama.id);
      _selectedEpisodeNos.remove(drama.id);
      _playUrls.remove(drama.id);
      _playEpisodeIds.remove(drama.id);
      _progress = 0;
      _seekDragLocked = false;
      _playing = true;
    });
    _playUrlFetchedAt.removeWhere((key, _) => key.startsWith('${drama.id}:'));
    _playUrlRetryCounts.removeWhere((key, _) => key.startsWith('${drama.id}:'));
    _loadingPlayUrls.removeWhere((key) => key.startsWith('${drama.id}:'));
    _seekProgressNotifier.value = const PlayerSeekProgress.hidden();
  }

  Future<void> _handleFeedEpisodeEnded(DramaModel drama) async {
    if (_isFirstEpisode(drama)) {
      await _openPlayPage(drama, episodeNo: 2);
      return;
    }
    await _playNextEpisode(drama);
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
  const _VideoHeader({required this.speed, required this.onSpeed});

  final double speed;
  final ValueChanged<double> onSpeed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Spacer(),
        PopupMenuButton<double>(
          tooltip: context.t('speed'),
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
      ],
    );
  }
}

class _EpisodeEntrance extends StatelessWidget {
  const _EpisodeEntrance({
    required this.total,
    required this.seekProgress,
    required this.seekController,
    required this.onDragStateChanged,
    required this.onTap,
  });

  final int total;
  final PlayerSeekProgress seekProgress;
  final PlayerSeekController? seekController;
  final ValueChanged<bool> onDragStateChanged;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dragging = seekProgress.dragging;
    return SizedBox(
      height: dragging ? 28 : 40,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!dragging)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.34),
                border: Border(
                  top: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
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
                  const Icon(Icons.playlist_play, color: AppTheme.brandGold),
                  const SizedBox(width: 8),
                  Text(
                    context.t('fullPlayback'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    context
                        .t('episodesCount')
                        .replaceFirst('{total}', '$total'),
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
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
              onDragStateChanged: onDragStateChanged,
              height: 3,
            ),
          ),
        ],
      ),
    );
  }
}

class _AutoPlayCountdown extends StatelessWidget {
  const _AutoPlayCountdown({required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.62),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        ),
        child: Text(
          context.t('autoPlayNext').replaceFirst('{seconds}', '$seconds'),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w900,
          ),
        ),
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
          child: Text(
            context.t('goldReward'),
            textAlign: TextAlign.center,
            style: const TextStyle(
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

class _VideoText extends StatelessWidget {
  const _VideoText({required this.drama, required this.episodeNo});

  final DramaModel drama;
  final int episodeNo;

  @override
  Widget build(BuildContext context) {
    final subtitle = drama.summary.trim();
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
          ],
        ),
        if (subtitle.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            context
                .t('episodeWithSubtitle')
                .replaceFirst('{episode}', '$episodeNo')
                .replaceFirst('{subtitle}', subtitle),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppTheme.textSecondary, height: 1.35),
          ),
        ],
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
  });

  final bool liked;
  final int progress;
  final DramaModel drama;
  final bool favorited;
  final VoidCallback onLike;
  final VoidCallback onFavorite;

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
          label: context.t('like'),
          active: liked,
          onTap: onLike,
        ),
        _RailButton(
          icon: favorited ? Icons.star : Icons.star_border,
          label: context.t('favorite'),
          active: favorited,
          onTap: onFavorite,
        ),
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
