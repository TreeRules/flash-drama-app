import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../api/playback_ad_api.dart';
import '../core/app_routes.dart';
import '../core/constants/app_theme.dart';
import '../l10n/app_text.dart';
import '../models/drama_model.dart';
import '../models/episode_model.dart';
import '../models/playback_ad_model.dart';
import '../providers/favorite_provider.dart';
import '../providers/history_provider.dart';
import '../providers/like_provider.dart';
import '../providers/player_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/empty_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/network_image_view.dart';
import '../widgets/player_layout.dart';
import '../utils/url_open_util.dart';

class PlayPageArgs {
  const PlayPageArgs({
    required this.dramaId,
    this.episodeId,
    this.episodeNo,
    this.initialDrama,
    this.initialPlayUrl = '',
  });

  final int dramaId;
  final int? episodeId;
  final int? episodeNo;
  final DramaModel? initialDrama;
  final String initialPlayUrl;
}

class PlayPage extends StatefulWidget {
  const PlayPage({super.key, required this.args});

  final PlayPageArgs args;

  @override
  State<PlayPage> createState() => _PlayPageState();
}

class _PlayPageState extends State<PlayPage> {
  bool _playing = true;
  bool _seekDragLocked = false;
  bool _seriesEnded = false;
  double _speed = 1;
  final ValueNotifier<PlayerSeekProgress> _seekProgressNotifier =
      ValueNotifier<PlayerSeekProgress>(const PlayerSeekProgress.hidden());
  final PlayerSeekController _seekController = PlayerSeekController();
  PageController? _episodePageController;
  int _episodePageCount = 0;
  int _episodePageIndex = 0;
  bool _ignoreNextPageChanged = false;
  Timer? _watchTimer;
  Timer? _adTimer;
  int _watchSeconds = 0;
  bool _rewardShown = false;
  String? _loadedAdEpisodeKey;
  final Map<String, List<PlaybackAdModel>> _playbackAdsByEpisodeKey = {};
  final Set<String> _playedAdPlacementKeys = {};
  final Map<String, int> _playUrlRetryCounts = {};
  PlaybackAdModel? _activeAd;
  String? _activeAdPlacementKey;
  int _adRemainingSeconds = 0;
  int _adElapsedSeconds = 0;
  bool _adCloseEnabled = false;

  @override
  void dispose() {
    _watchTimer?.cancel();
    _adTimer?.cancel();
    _episodePageController?.dispose();
    _seekProgressNotifier.dispose();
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
        episodeNo: widget.args.episodeNo,
        initialDrama: widget.args.initialDrama,
        initialPlayUrl: widget.args.initialPlayUrl,
      );
      if (!mounted) {
        return;
      }
      await context.read<HistoryProvider>().recordWatched(
        drama: playerProvider.drama,
        episode: playerProvider.currentEpisode,
      );
      unawaited(_loadPlaybackAds(playerProvider));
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
              return Scaffold(
                appBar: AppTopBar(title: context.t('play')),
                body: LoadingView(message: context.t('loadingPlay')),
              );
            }
            final drama = provider.drama;
            if (drama == null) {
              return Scaffold(
                appBar: AppTopBar(title: context.t('play')),
                body: EmptyView(
                  title: context.t('dramaNotFound'),
                  subtitle: context.t('playMissingSubtitle'),
                  onRetry: () => context.read<PlayerProvider>().loadDrama(
                    dramaId: widget.args.dramaId,
                    episodeId: widget.args.episodeId,
                    episodeNo: widget.args.episodeNo,
                    initialDrama: widget.args.initialDrama,
                    initialPlayUrl: widget.args.initialPlayUrl,
                  ),
                ),
              );
            }
            final current = provider.currentEpisode;
            final total = provider.episodes.isNotEmpty
                ? provider.episodes.length
                : drama.displayEpisodeCount;
            final currentIndex = _currentEpisodeIndex(
              provider.episodes,
              current,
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
              physics: _seekDragLocked || _activeAd != null
                  ? const NeverScrollableScrollPhysics()
                  : const PageScrollPhysics(),
              scrollDirection: Axis.vertical,
              itemCount: provider.episodes.isEmpty
                  ? 1
                  : provider.episodes.length,
              onPageChanged: (index) {
                if (_ignoreNextPageChanged) {
                  _ignoreNextPageChanged = false;
                  return;
                }
                _selectEpisodeByIndex(provider, index);
              },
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
    final playUrl = isCurrent ? provider.currentPlayUrl : '';
    final playError = isCurrent ? provider.playError : null;
    final seeking = isCurrent && _seekDragLocked;
    final adVisible = isCurrent && _activeAd != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (adVisible) {
          return;
        }
        setState(() {
          _seriesEnded = false;
          _playing = !_playing;
        });
      },
      child: Stack(
        children: [
          Positioned.fill(
            child: PlayerLayout(
              playUrl: playUrl,
              coverUrl: episode?.coverUrl.isNotEmpty == true
                  ? episode!.coverUrl
                  : drama.coverUrl,
              title: episode == null
                  ? drama.displayTitle
                  : context
                        .t('episodeNo')
                        .replaceFirst(
                          '{episode}',
                          '${episode.episodeNo > 0 ? episode.episodeNo : currentNo}',
                        ),
              aspectRatio: 9 / 16,
              playing: isCurrent && _playing,
              playbackSpeed: _speed,
              seekController: isCurrent ? _seekController : null,
              onSeekProgressChanged: isCurrent ? _handleSeekProgress : null,
              onEnded: isCurrent ? () => _playNextEpisode(provider) : null,
              onError: isCurrent
                  ? (_) => _refreshCurrentPlayUrlAfterError(provider)
                  : null,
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
          if (!seeking && !adVisible)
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
                      context
                          .t('episodeNo')
                          .replaceFirst('{episode}', '$currentNo'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  _PlaybackSpeedButton(
                    speed: _speed,
                    onSpeed: (value) => setState(() => _speed = value),
                  ),
                ],
              ),
            ),
          if (_seriesEnded && isCurrent && !seeking)
            const Center(child: _SeriesEndedOverlay())
          else if (playError != null && !seeking)
            Center(child: _PlayErrorOverlay(message: playError))
          else if (!_playing && isCurrent && !seeking)
            Center(
              child: GestureDetector(
                onTap: () => setState(() {
                  _seriesEnded = false;
                  _playing = true;
                }),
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
          if (!seeking && !adVisible)
            Positioned(
              right: 14,
              bottom: selectorBottom + 78,
              child: _PlayerActionRail(
                liked: liked,
                favorited: favorited,
                onLike: () => context.read<LikeProvider>().toggle(drama),
                onFavorite: () =>
                    context.read<FavoriteProvider>().toggle(drama),
              ),
            ),
          if (!seeking && !adVisible)
            Positioned(
              left: 16,
              right: 88,
              bottom: selectorBottom + 66,
              child: _PlayerText(
                title: drama.displayTitle,
                subtitle: drama.summary,
              ),
            ),
          if (!adVisible)
            Positioned(
              left: 10,
              right: 10,
              bottom: selectorBottom,
              child: ValueListenableBuilder<PlayerSeekProgress>(
                valueListenable: _seekProgressNotifier,
                builder: (context, seekProgress, _) {
                  return _EpisodeSelectorBar(
                    title: drama.displayTitle,
                    currentNo: currentNo,
                    total: total,
                    seekProgress: isCurrent
                        ? seekProgress
                        : const PlayerSeekProgress.hidden(),
                    seekController: isCurrent ? _seekController : null,
                    onDragStateChanged: _setSeekDragLocked,
                    onTap: () => _showEpisodeSheet(context, provider),
                  );
                },
              ),
            ),
          if (adVisible)
            Positioned.fill(
              child: _PlaybackAdOverlay(
                ad: _activeAd!,
                remainingSeconds: _adRemainingSeconds,
                closeEnabled: _adCloseEnabled,
                onTap: () => _openActiveAd(_activeAd!),
                onClose: _completePlaybackAd,
                onEnded: _completePlaybackAd,
                onSubscribe: _openMemberCenterForAd,
              ),
            ),
        ],
      ),
    );
  }

  void _ensureEpisodePageController({
    required int initialPage,
    required int pageCount,
  }) {
    if (_episodePageController != null && _episodePageCount == pageCount) {
      if (_episodePageIndex != initialPage) {
        _episodePageIndex = initialPage;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final controller = _episodePageController;
          if (!mounted ||
              controller == null ||
              !controller.hasClients ||
              initialPage < 0 ||
              initialPage >= _episodePageCount) {
            return;
          }
          _ignoreNextPageChanged = true;
          controller.jumpToPage(initialPage);
        });
      }
      return;
    }
    _episodePageController?.dispose();
    _episodePageCount = pageCount;
    _episodePageIndex = initialPage;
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
      _seekDragLocked = false;
      _seriesEnded = false;
      _playing = true;
      _episodePageIndex = index;
    });
    _seekProgressNotifier.value = const PlayerSeekProgress.hidden();
    await context.read<HistoryProvider>().recordWatched(
      drama: provider.drama,
      episode: provider.currentEpisode,
    );
    unawaited(_loadPlaybackAds(provider));
  }

  Future<void> _refreshCurrentPlayUrlAfterError(PlayerProvider provider) async {
    final dramaId = provider.drama?.id ?? 0;
    final episodeId = provider.currentEpisode?.id ?? 0;
    if (dramaId <= 0 || episodeId <= 0) {
      return;
    }
    final key = '$dramaId:$episodeId';
    final retryCount = _playUrlRetryCounts[key] ?? 0;
    if (retryCount >= 2) {
      return;
    }
    _playUrlRetryCounts[key] = retryCount + 1;
    await provider.refreshCurrentPlayUrl();
  }

  void _setSeekDragLocked(bool locked) {
    if (!mounted || _seekDragLocked == locked) {
      return;
    }
    setState(() => _seekDragLocked = locked);
  }

  Future<void> _loadPlaybackAds(PlayerProvider provider) async {
    final dramaId = provider.drama?.id ?? 0;
    final episodeId = provider.currentEpisode?.id ?? 0;
    if (dramaId <= 0 || episodeId <= 0) {
      return;
    }
    final key = '$dramaId:$episodeId';
    if (_loadedAdEpisodeKey == key) {
      return;
    }
    _adTimer?.cancel();
    if (_isMemberAdFree()) {
      if (mounted) {
        setState(() {
          _loadedAdEpisodeKey = key;
          _playbackAdsByEpisodeKey[key] = const [];
          _activeAd = null;
          _activeAdPlacementKey = null;
          _adRemainingSeconds = 0;
          _adElapsedSeconds = 0;
          _adCloseEnabled = false;
        });
      } else {
        _loadedAdEpisodeKey = key;
        _playbackAdsByEpisodeKey[key] = const [];
      }
      return;
    }
    if (mounted) {
      setState(() {
        _loadedAdEpisodeKey = key;
        _activeAd = null;
        _activeAdPlacementKey = null;
        _adRemainingSeconds = 0;
        _adElapsedSeconds = 0;
        _adCloseEnabled = false;
      });
    } else {
      _loadedAdEpisodeKey = key;
    }
    try {
      final ads = await PlaybackAdApi.fetchPlaybackAds(
        dramaId: dramaId,
        episodeId: episodeId,
      );
      ads.sort((a, b) {
        final byTrigger = a.triggerSecond.compareTo(b.triggerSecond);
        if (byTrigger != 0) {
          return byTrigger;
        }
        return b.sortWeight.compareTo(a.sortWeight);
      });
      if (!mounted || _loadedAdEpisodeKey != key) {
        return;
      }
      _playbackAdsByEpisodeKey[key] = ads;
      _maybeShowPlaybackAdAt(
        episodeKey: key,
        position: _seekProgressNotifier.value.position,
      );
    } catch (_) {
      // 广告接口失败不影响正片播放。
    }
  }

  void _handleSeekProgress(PlayerSeekProgress progress) {
    _seekProgressNotifier.value = progress;
    if (progress.dragging) {
      return;
    }
    final provider = context.read<PlayerProvider>();
    final episodeKey = _currentEpisodeKey(provider);
    if (episodeKey == null) {
      return;
    }
    _maybeShowPlaybackAdAt(episodeKey: episodeKey, position: progress.position);
  }

  bool _isMemberAdFree() {
    return context.read<UserProvider>().user?.memberActive == true;
  }

  String? _currentEpisodeKey(PlayerProvider provider) {
    final dramaId = provider.drama?.id ?? 0;
    final episodeId = provider.currentEpisode?.id ?? 0;
    if (dramaId <= 0 || episodeId <= 0) {
      return null;
    }
    return '$dramaId:$episodeId';
  }

  void _maybeShowPlaybackAdAt({
    required String episodeKey,
    required Duration position,
  }) {
    if (!mounted || _activeAd != null || _isMemberAdFree()) {
      return;
    }
    final positionSeconds = position.inSeconds;
    final ads = _playbackAdsByEpisodeKey[episodeKey] ?? const [];
    for (final ad in ads) {
      final placementKey = _adPlacementKey(episodeKey, ad);
      if (_playedAdPlacementKeys.contains(placementKey)) {
        continue;
      }
      if (positionSeconds < ad.triggerSecond) {
        continue;
      }
      _showPlaybackAd(ad, episodeKey: episodeKey, placementKey: placementKey);
      return;
    }
  }

  String _adPlacementKey(String episodeKey, PlaybackAdModel ad) {
    if (ad.placementId > 0) {
      return '$episodeKey:placement:${ad.placementId}';
    }
    if (ad.id > 0) {
      return '$episodeKey:ad:${ad.id}';
    }
    return '$episodeKey:media:${ad.mediaUrl}';
  }

  void _showPlaybackAd(
    PlaybackAdModel ad, {
    required String episodeKey,
    required String placementKey,
  }) {
    _adTimer?.cancel();
    final forcePlaySeconds = ad.forcePlaySeconds;
    setState(() {
      _activeAdPlacementKey = placementKey;
      _playing = false;
      _activeAd = ad;
      _adElapsedSeconds = 0;
      _adCloseEnabled = forcePlaySeconds != null && forcePlaySeconds <= 0;
      _adRemainingSeconds = forcePlaySeconds == null
          ? 0
          : forcePlaySeconds.clamp(0, 999);
    });
    if (ad.isVideo && forcePlaySeconds == null) {
      return;
    }
    _adTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final activeAd = _activeAd;
      if (activeAd == null) {
        timer.cancel();
        return;
      }
      final elapsedSeconds = _adElapsedSeconds + 1;
      final forceSeconds = activeAd.forcePlaySeconds;
      final closeEnabled =
          _adCloseEnabled ||
          (forceSeconds != null && elapsedSeconds >= forceSeconds);
      if (!activeAd.isVideo && elapsedSeconds >= activeAd.safeDisplaySeconds) {
        _completePlaybackAd();
        return;
      }
      setState(() {
        _adElapsedSeconds = elapsedSeconds;
        _adCloseEnabled = closeEnabled;
        _adRemainingSeconds = forceSeconds == null
            ? 0
            : (forceSeconds - elapsedSeconds).clamp(0, 999);
      });
    });
  }

  void _completePlaybackAd() {
    _adTimer?.cancel();
    _adTimer = null;
    if (!mounted) {
      return;
    }
    setState(() {
      final placementKey = _activeAdPlacementKey;
      if (placementKey != null) {
        _playedAdPlacementKeys.add(placementKey);
      }
      _activeAd = null;
      _activeAdPlacementKey = null;
      _adRemainingSeconds = 0;
      _adElapsedSeconds = 0;
      _adCloseEnabled = false;
      _playing = true;
    });
  }

  Future<void> _openMemberCenterForAd() async {
    await AppRoutes.push(context, AppRoutes.memberCenter);
    if (!mounted || !_isMemberAdFree()) {
      return;
    }
    _completePlaybackAd();
  }

  Future<void> _openActiveAd(PlaybackAdModel ad) async {
    if (ad.jumpUrl.trim().isEmpty) {
      return;
    }
    await UrlOpenUtil.open(ad.jumpUrl);
  }

  Future<void> _playNextEpisode(PlayerProvider provider) async {
    final episodes = provider.episodes;
    final current = provider.currentEpisode;
    final index = _currentEpisodeIndex(episodes, current);
    final nextIndex = index + 1;
    if (nextIndex <= 0 || nextIndex >= episodes.length) {
      if (mounted) {
        setState(() {
          _seriesEnded = true;
          _playing = false;
          _seekDragLocked = false;
        });
      }
      return;
    }
    _ignoreNextPageChanged = true;
    await _episodePageController?.animateToPage(
      nextIndex,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
    await _selectEpisodeByIndex(provider, nextIndex);
  }

  int _currentEpisodeIndex(List<EpisodeModel> episodes, EpisodeModel? current) {
    if (current == null || episodes.isEmpty) {
      return -1;
    }
    if (current.id > 0) {
      final index = episodes.indexWhere((episode) => episode.id == current.id);
      if (index >= 0) {
        return index;
      }
    }
    if (current.episodeNo > 0) {
      return episodes.indexWhere(
        (episode) => episode.episodeNo == current.episodeNo,
      );
    }
    return -1;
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
                            drama == null
                                ? context.t('episodeSelection')
                                : drama.displayTitle,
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
                            context
                                .t('completedEpisodeCount')
                                .replaceFirst('{total}', '${episodes.length}'),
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
                Text(
                  context.t('episodeSelection'),
                  style: const TextStyle(
                    color: Color(0xFF111827),
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                if (episodes.isEmpty)
                  EmptyView(
                    title: context.t('noEpisodes'),
                    subtitle: context.t('episodesEmptySubtitle'),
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
                      final episodeNo = episode.episodeNo == 0
                          ? index + 1
                          : episode.episodeNo;
                      final currentEpisode = provider.currentEpisode;
                      final selected = episode.id > 0
                          ? currentEpisode?.id == episode.id
                          : currentEpisode?.episodeNo == episodeNo;
                      return _EpisodeButton(
                        text: '$episodeNo',
                        selected: selected,
                        onTap: () async {
                          Navigator.pop(sheetContext);
                          _ignoreNextPageChanged = true;
                          _episodePageController?.jumpToPage(index);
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

class _PlaybackSpeedButton extends StatelessWidget {
  const _PlaybackSpeedButton({required this.speed, required this.onSpeed});

  final double speed;
  final ValueChanged<double> onSpeed;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<double>(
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
        child: const Icon(Icons.speed_rounded, color: Colors.white, size: 20),
      ),
    );
  }
}

class _PlaybackAdOverlay extends StatelessWidget {
  const _PlaybackAdOverlay({
    required this.ad,
    required this.remainingSeconds,
    required this.closeEnabled,
    required this.onTap,
    required this.onClose,
    required this.onEnded,
    required this.onSubscribe,
  });

  final PlaybackAdModel ad;
  final int remainingSeconds;
  final bool closeEnabled;
  final VoidCallback onTap;
  final VoidCallback onClose;
  final VoidCallback onEnded;
  final VoidCallback onSubscribe;

  @override
  Widget build(BuildContext context) {
    final hasJump = ad.jumpUrl.trim().isNotEmpty;
    return Material(
      color: Colors.black,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A1010),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppTheme.brandGold.withValues(alpha: 0.42),
                      ),
                    ),
                    child: Text(
                      context.t('adUnlock'),
                      style: const TextStyle(
                        color: AppTheme.brandGold,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (ad.forcePlaySeconds != null && closeEnabled)
                    IconButton(
                      onPressed: onClose,
                      icon: const Icon(Icons.close, color: Colors.white),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: const BorderSide(color: Colors.white24),
                        ),
                      ),
                    )
                  else if (ad.forcePlaySeconds != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Text(
                        context
                            .t('secondsToUnlock')
                            .replaceFirst(
                              '{seconds}',
                              '${remainingSeconds.clamp(0, 999)}',
                            ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: GestureDetector(
                  onTap: hasJump ? onTap : null,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: DecoratedBox(
                      decoration: const BoxDecoration(color: Color(0xFF12090A)),
                      child: ad.isVideo
                          ? PlayerLayout(
                              playUrl: ad.mediaUrl,
                              title: ad.displayTitle,
                              aspectRatio: 9 / 16,
                              playing: true,
                              onEnded: onEnded,
                              onError: (_) => onEnded(),
                            )
                          : NetworkImageView(
                              url: ad.mediaUrl,
                              borderRadius: 0,
                              fit: BoxFit.contain,
                            ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 180,
                    maxWidth: 220,
                  ),
                  child: FilledButton.icon(
                    onPressed: onSubscribe,
                    icon: const Icon(Icons.workspace_premium, size: 18),
                    label: Text(
                      context.t('memberAdFree'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.brandGold,
                      foregroundColor: AppTheme.darkBg,
                      minimumSize: const Size(0, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SeriesEndedOverlay extends StatelessWidget {
  const _SeriesEndedOverlay();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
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
          child: const Icon(Icons.pause_rounded, color: Colors.white, size: 42),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.62),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
          ),
          child: Text(
            context.t('episodeFinished'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}

class _PlayErrorOverlay extends StatelessWidget {
  const _PlayErrorOverlay({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 260),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.66),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          height: 1.35,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

// ignore: unused_element
class _SeriesEndedTip extends StatelessWidget {
  const _SeriesEndedTip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Text(
        context.t('episodeFinished'),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _PlayerActionRail extends StatelessWidget {
  const _PlayerActionRail({
    required this.liked,
    required this.favorited,
    required this.onLike,
    required this.onFavorite,
  });

  final bool liked;
  final bool favorited;
  final VoidCallback onLike;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _PlayerActionButton(
          icon: liked ? Icons.favorite : Icons.favorite_border,
          label: context.t('like'),
          active: liked,
          onTap: onLike,
        ),
        _PlayerActionButton(
          icon: favorited ? Icons.star : Icons.star_border,
          label: context.t('favorite'),
          active: favorited,
          onTap: onFavorite,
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
    required this.onDragStateChanged,
    required this.onTap,
  });

  final String title;
  final int currentNo;
  final int total;
  final PlayerSeekProgress seekProgress;
  final PlayerSeekController? seekController;
  final ValueChanged<bool> onDragStateChanged;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dragging = seekProgress.dragging;
    return SizedBox(
      height: dragging ? 36 : 40,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!dragging)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white24),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      context
                          .t('playTitleProgress')
                          .replaceFirst('{title}', title)
                          .replaceFirst('{episode}', '$currentNo')
                          .replaceFirst('{total}', '$total'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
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
