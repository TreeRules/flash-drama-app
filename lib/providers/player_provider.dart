import 'package:flutter/foundation.dart';

import '../api/drama_api.dart';
import '../api/history_api.dart';
import '../models/drama_model.dart';
import '../models/episode_model.dart';

class PlayerProvider extends ChangeNotifier {
  DramaModel? _drama;
  EpisodeModel? _currentEpisode;
  final List<EpisodeModel> _episodes = [];
  bool _loading = false;

  DramaModel? get drama => _drama;
  EpisodeModel? get currentEpisode => _currentEpisode;
  List<EpisodeModel> get episodes => List.unmodifiable(_episodes);
  bool get loading => _loading;
  String get currentPlayUrl => _currentEpisode?.playableUrl ?? '';

  Future<void> loadDrama({required int dramaId, int? episodeId}) async {
    _loading = true;
    notifyListeners();
    try {
      final detail = await DramaApi.fetchDetail(dramaId);
      final remoteEpisodes = detail.episodes.isNotEmpty
          ? detail.episodes
          : await DramaApi.fetchEpisodes(dramaId);
      _drama = detail.copyWith(episodes: remoteEpisodes);
      _episodes
        ..clear()
        ..addAll(remoteEpisodes);
      if (_episodes.isNotEmpty) {
        final matched = _episodes.where((item) => item.id == episodeId);
        await selectEpisode(
          matched.isNotEmpty ? matched.first : _episodes.first,
        );
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> selectEpisode(EpisodeModel episode) async {
    _currentEpisode = episode;
    notifyListeners();
    if (episode.playableUrl.isEmpty && episode.dramaId > 0 && episode.id > 0) {
      try {
        final withPlayUrl = await DramaApi.fetchEpisodePlay(
          dramaId: episode.dramaId,
          episodeId: episode.id,
        );
        if (withPlayUrl.playableUrl.isNotEmpty) {
          _currentEpisode = withPlayUrl;
          final index = _episodes.indexWhere((item) => item.id == episode.id);
          if (index >= 0) {
            _episodes[index] = withPlayUrl;
          }
          notifyListeners();
        }
      } catch (_) {
        // 当前后端公开的 episode DTO 尚未包含 videoUrl，这里保留播放地址接口接入点。
      }
    }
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
