import '../core/network/dio_client.dart';
import '../models/history_record.dart';
import 'api_paths.dart';

class HistoryApi {
  HistoryApi._();

  static Future<List<HistoryRecord>> fetchList({bool showError = false}) {
    return DioClient.instance.get<List<HistoryRecord>>(
      ApiPaths.historyList,
      decoder: (data) => (data as List? ?? const [])
          .map(HistoryRecord.fromJson)
          .toList(growable: false),
      showError: showError,
    );
  }

  static Future<void> save({
    required int dramaId,
    required int episodeId,
    int watchSeconds = 0,
  }) {
    return DioClient.instance.post<void>(
      ApiPaths.historySave,
      data: {
        'dramaId': dramaId,
        'episodeId': episodeId,
        'watchSeconds': watchSeconds,
      },
      decoder: (_) {},
      showError: false,
    );
  }
}
