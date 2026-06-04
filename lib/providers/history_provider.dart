import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/history_api.dart';
import '../models/drama_model.dart';
import '../models/episode_model.dart';
import '../models/history_record.dart';
import '../models/user_model.dart';
import '../utils/cache_util.dart';

class HistoryProvider extends ChangeNotifier {
  static const _historyKeyPrefix = 'flash_drama_watch_history';

  final List<HistoryRecord> _records = [];
  bool _loading = false;
  String _loadedAccountKey = '';

  List<HistoryRecord> get records => List.unmodifiable(_records);
  bool get loading => _loading;

  Future<void> loadHistory() async {
    final accountKey = _currentAccountKey();
    if (_loadedAccountKey != accountKey) {
      _records.clear();
      _loadedAccountKey = accountKey;
    }
    _loading = true;
    notifyListeners();
    try {
      final sorted = [...await _readLocalHistory(accountKey)]
        ..sort((a, b) {
          final left = a.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final right = b.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return right.compareTo(left);
        });
      _records
        ..clear()
        ..addAll(sorted);
      _loadedAccountKey = accountKey;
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
    final accountKey = _currentAccountKey();
    if (accountKey.isEmpty) {
      return;
    }
    final dramaId = drama?.id ?? episode?.dramaId ?? 0;
    final episodeId = episode?.id ?? 0;
    if (drama == null || dramaId <= 0 || episodeId <= 0) {
      return;
    }
    if (_loadedAccountKey != accountKey) {
      _records
        ..clear()
        ..addAll(await _readLocalHistory(accountKey));
      _loadedAccountKey = accountKey;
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
    await _saveLocalHistory(accountKey, _records);
    notifyListeners();

    try {
      await HistoryApi.save(
        dramaId: dramaId,
        episodeId: episodeId,
        watchSeconds: watchSeconds,
      );
    } catch (_) {
      // Keep the local record even when remote history sync is unavailable.
    }
  }

  void _upsert(HistoryRecord record) {
    final dramaId = record.drama?.id ?? 0;
    _records.removeWhere((item) => item.drama?.id == dramaId);
    _records.insert(0, record);
  }

  String _currentAccountKey() {
    final account = _accountOf(CacheUtil.readUser()).trim().toLowerCase();
    if (account.isEmpty) {
      return '';
    }
    return '${_historyKeyPrefix}_$account';
  }

  String _accountOf(UserModel? user) {
    if (user == null) {
      return '';
    }
    if (user.email.trim().isNotEmpty) {
      return user.email;
    }
    if (user.username.trim().contains('@')) {
      return user.username;
    }
    if (user.emailMasked.trim().isNotEmpty) {
      return user.emailMasked;
    }
    return user.username;
  }

  Future<List<HistoryRecord>> _readLocalHistory(String key) async {
    if (key.isEmpty) {
      return const [];
    }
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    try {
      final values = jsonDecode(raw);
      if (values is! List) {
        return const [];
      }
      return values
          .whereType<Map>()
          .map((item) => item.map((key, value) => MapEntry('$key', value)))
          .map(HistoryRecord.fromJson)
          .where((record) => record.drama?.id != 0)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> _saveLocalHistory(
    String key,
    List<HistoryRecord> records,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final values = records.take(80).map(_recordToJson).toList();
    await prefs.setString(key, jsonEncode(values));
  }

  Map<String, dynamic> _recordToJson(HistoryRecord record) {
    return {
      'id': record.id,
      'drama': record.drama?.toJson(),
      'episode': record.episode?.toJson(),
      'watchSeconds': record.watchSeconds,
      'updatedAt': record.updatedAt?.toIso8601String(),
    };
  }
}
