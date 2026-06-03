import 'package:flutter/foundation.dart';

import '../api/drama_api.dart';
import '../api/history_api.dart';
import '../l10n/app_text.dart';
import '../models/drama_model.dart';
import '../models/episode_model.dart';

class PlayerProvider extends ChangeNotifier {
  DramaModel? _drama;
  EpisodeModel? _currentEpisode;
  final List<EpisodeModel> _episodes = [];
  bool _loading = false;
  String? _playError;

  DramaModel? get drama => _drama;
  EpisodeModel? get currentEpisode => _currentEpisode;
  List<EpisodeModel> get episodes => List.unmodifiable(_episodes);
  bool get loading => _loading;
  String get currentPlayUrl => _currentEpisode?.playableUrl ?? '';
  String? get playError => _playError;

  Future<void> loadDrama({
    required int dramaId,
    int? episodeId,
    int? episodeNo,
    DramaModel? initialDrama,
    String initialPlayUrl = '',
  }) async {
    _loading = true;
    _drama = initialDrama;
    _currentEpisode = _initialEpisode(
      dramaId: dramaId,
      episodeId: episodeId,
      episodeNo: episodeNo,
      initialDrama: initialDrama,
      initialPlayUrl: initialPlayUrl,
    );
    _playError = null;
    _episodes.clear();
    notifyListeners();
    try {
      final detail = await DramaApi.fetchDetail(dramaId);
      final remoteEpisodes = _normalizeEpisodes(
        detail.episodes.isNotEmpty
            ? detail.episodes
            : await DramaApi.fetchEpisodes(dramaId),
      );
      _drama = detail.copyWith(episodes: remoteEpisodes);
      _episodes
        ..clear()
        ..addAll(remoteEpisodes);
      if (_episodes.isNotEmpty) {
        final matchedByNo = episodeNo == null
            ? -1
            : _episodes.indexWhere((item) => item.episodeNo == episodeNo);
        final fallbackByNo = episodeNo == null ? -1 : episodeNo - 1;
        final matchedById = episodeId == null || episodeId <= 0
            ? -1
            : _episodes.indexWhere((item) => item.id == episodeId);
        final matchedIndex = matchedByNo >= 0
            ? matchedByNo
            : fallbackByNo >= 0 && fallbackByNo < _episodes.length
            ? fallbackByNo
            : matchedById >= 0
            ? matchedById
            : 0;
        var selectedEpisode = _episodes[matchedIndex];
        if (_shouldUseInitialPlayUrl(
          selectedEpisode,
          episodeId: episodeId,
          episodeNo: episodeNo,
          initialPlayUrl: initialPlayUrl,
        )) {
          selectedEpisode = EpisodeModel(
            id: selectedEpisode.id,
            dramaId: selectedEpisode.dramaId > 0
                ? selectedEpisode.dramaId
                : dramaId,
            episodeNo: selectedEpisode.episodeNo,
            title: selectedEpisode.title,
            summary: selectedEpisode.summary,
            coverUrl: selectedEpisode.coverUrl,
            playUrl: initialPlayUrl,
            videoUrl: selectedEpisode.videoUrl,
            durationSeconds: selectedEpisode.durationSeconds,
            accessType: selectedEpisode.accessType,
            coinPrice: selectedEpisode.coinPrice,
            supportMember: selectedEpisode.supportMember,
            adFree: selectedEpisode.adFree,
            publishedAt: selectedEpisode.publishedAt,
          );
          _episodes[matchedIndex] = selectedEpisode;
        }
        await selectEpisode(selectedEpisode);
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  EpisodeModel? _initialEpisode({
    required int dramaId,
    int? episodeId,
    int? episodeNo,
    DramaModel? initialDrama,
    required String initialPlayUrl,
  }) {
    if (initialDrama == null && initialPlayUrl.isEmpty) {
      return null;
    }
    final resolvedEpisodeId = episodeId != null && episodeId > 0
        ? episodeId
        : initialDrama?.firstEpisodeId ?? 0;
    final resolvedEpisodeNo = episodeNo != null && episodeNo > 0
        ? episodeNo
        : initialDrama?.firstEpisodeNo ?? 1;
    return EpisodeModel(
      id: resolvedEpisodeId,
      dramaId: dramaId,
      episodeNo: resolvedEpisodeNo,
      coverUrl: initialDrama?.coverUrl ?? '',
      playUrl: initialPlayUrl,
    );
  }

  bool _shouldUseInitialPlayUrl(
    EpisodeModel episode, {
    int? episodeId,
    int? episodeNo,
    required String initialPlayUrl,
  }) {
    if (initialPlayUrl.isEmpty || episode.playableUrl.isNotEmpty) {
      return false;
    }
    final sameId = episodeId != null && episodeId > 0 && episode.id == episodeId;
    final sameNo =
        episodeNo != null && episodeNo > 0 && episode.episodeNo == episodeNo;
    return sameId || sameNo || episodeId == null && episodeNo == null;
  }

  List<EpisodeModel> _normalizeEpisodes(List<EpisodeModel> episodes) {
    if (episodes.length < 2) {
      return episodes;
    }
    final hasEpisodeNo = episodes.every((item) => item.episodeNo > 0);
    if (!hasEpisodeNo) {
      return episodes;
    }
    final sorted = [...episodes]
      ..sort((a, b) => a.episodeNo.compareTo(b.episodeNo));
    return sorted;
  }

  Future<void> selectEpisode(EpisodeModel episode) async {
    _currentEpisode = episode;
    _playError = null;
    notifyListeners();
    final dramaId = episode.dramaId > 0 ? episode.dramaId : _drama?.id ?? 0;
    if (episode.playableUrl.isEmpty && dramaId > 0 && episode.id > 0) {
      try {
        final withPlayUrl = await DramaApi.fetchEpisodePlay(
          dramaId: dramaId,
          episodeId: episode.id,
        );
        if (withPlayUrl.playableUrl.isNotEmpty) {
          final playableEpisode = _mergePlayableEpisode(
            source: episode,
            playable: withPlayUrl,
            dramaId: dramaId,
          );
          _currentEpisode = playableEpisode;
          final index = _episodes.indexWhere((item) => item.id == episode.id);
          if (index >= 0) {
            _episodes[index] = playableEpisode;
          }
          notifyListeners();
        } else {
          _playError = AppText.cached('episodeNoPlayUrl');
          notifyListeners();
        }
      } catch (_) {
        _playError = AppText.cached('episodeCannotPlay');
        notifyListeners();
        // 当前后端公开的 episode DTO 尚未包含 videoUrl，这里保留播放地址接口接入点。
      }
    }
  }

  Future<void> refreshCurrentPlayUrl() async {
    final episode = _currentEpisode;
    final dramaId = episode?.dramaId ?? _drama?.id ?? 0;
    final episodeId = episode?.id ?? 0;
    if (episode == null || dramaId <= 0 || episodeId <= 0) {
      return;
    }
    try {
      final withPlayUrl = await DramaApi.fetchEpisodePlay(
        dramaId: dramaId,
        episodeId: episodeId,
      );
      if (withPlayUrl.playableUrl.isEmpty) {
        return;
      }
      final playableEpisode = _mergePlayableEpisode(
        source: episode,
        playable: withPlayUrl,
        dramaId: dramaId,
      );
      _currentEpisode = playableEpisode;
      final index = _episodes.indexWhere((item) => item.id == episodeId);
      if (index >= 0) {
        _episodes[index] = playableEpisode;
      }
      _playError = null;
      notifyListeners();
    } catch (_) {
      // Keep the previous error state visible; the current URL may simply be bad.
    }
  }

  EpisodeModel _mergePlayableEpisode({
    required EpisodeModel source,
    required EpisodeModel playable,
    required int dramaId,
  }) {
    return EpisodeModel(
      id: source.id,
      dramaId: source.dramaId > 0 ? source.dramaId : dramaId,
      episodeNo: source.episodeNo,
      title: playable.title.isNotEmpty ? playable.title : source.title,
      summary: playable.summary.isNotEmpty ? playable.summary : source.summary,
      coverUrl: playable.coverUrl.isNotEmpty
          ? playable.coverUrl
          : source.coverUrl,
      videoUrl: playable.videoUrl.isNotEmpty
          ? playable.videoUrl
          : source.videoUrl,
      playUrl: playable.playUrl.isNotEmpty ? playable.playUrl : source.playUrl,
      durationSeconds: playable.durationSeconds > 0
          ? playable.durationSeconds
          : source.durationSeconds,
      accessType: playable.accessType > 0
          ? playable.accessType
          : source.accessType,
      coinPrice: playable.coinPrice > 0 ? playable.coinPrice : source.coinPrice,
      supportMember: playable.supportMember > 0
          ? playable.supportMember
          : source.supportMember,
      adFree: playable.adFree > 0 ? playable.adFree : source.adFree,
      publishedAt: playable.publishedAt ?? source.publishedAt,
    );
  }

  Future<void> recordHistory({int watchSeconds = 0}) async {
    final dramaId = _drama?.id ?? _currentEpisode?.dramaId ?? 0;
    final episodeId = _currentEpisode?.id ?? 0;
    if (dramaId == 0 || episodeId == 0) {
      return;
    }
    await HistoryApi.save(
      dramaId: dramaId,
      episodeId: episodeId,
      watchSeconds: watchSeconds,
    );
  }
}
