import 'package:flutter/foundation.dart';

import '../api/history_api.dart';
import '../models/drama_model.dart';
import '../models/episode_model.dart';
import '../models/history_record.dart';

class HistoryProvider extends ChangeNotifier {
  final List<HistoryRecord> _records = [];
  bool _loading = false;

  List<HistoryRecord> get records => List.unmodifiable(_records);
  bool get loading => _loading;

  Future<void> loadHistory() async {
    _loading = true;
    notifyListeners();
    try {
      final list = await HistoryApi.fetchList();
      final sorted = [...list]
        ..sort((a, b) {
          final left = a.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final right = b.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return right.compareTo(left);
        });
      _records
        ..clear()
        ..addAll(sorted);
    } catch (_) {
      // 预留接口尚未实现时保持空列表。
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> recordWatched({
    required DramaModel? drama,
    required EpisodeModel? episode,
    int watchSeconds = 0,
  }) async {
    final dramaId = drama?.id ?? episode?.dramaId ?? 0;
    final episodeId = episode?.id ?? 0;
    if (drama == null || dramaId <= 0 || episodeId <= 0) {
      return;
    }

    final safeEpisode = episode!.dramaId > 0
        ? episode
        : EpisodeModel(
            id: episode.id,
            dramaId: dramaId,
            episodeNo: episode.episodeNo,
            title: episode.title,
            summary: episode.summary,
            coverUrl: episode.coverUrl,
            videoUrl: episode.videoUrl,
            playUrl: episode.playUrl,
            durationSeconds: episode.durationSeconds,
            accessType: episode.accessType,
            coinPrice: episode.coinPrice,
            supportMember: episode.supportMember,
            adFree: episode.adFree,
            publishedAt: episode.publishedAt,
          );
    final record = HistoryRecord(
      id: DateTime.now().millisecondsSinceEpoch,
      drama: drama,
      episode: safeEpisode,
      watchSeconds: watchSeconds,
      updatedAt: DateTime.now(),
    );

    _upsert(record);
    notifyListeners();

    try {
      await HistoryApi.save(
        dramaId: dramaId,
        episodeId: episodeId,
        watchSeconds: watchSeconds,
      );
    } catch (_) {
      // 保留本次真实播放产生的本地记录，后续下拉刷新以后端列表校准。
    }
  }

  void _upsert(HistoryRecord record) {
    final dramaId = record.drama?.id ?? 0;
    _records.removeWhere((item) => item.drama?.id == dramaId);
    _records.insert(0, record);
  }
}
