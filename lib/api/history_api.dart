import '../core/network/dio_client.dart';
import '../models/history_record.dart';
import '../utils/json_reader.dart';
import 'api_paths.dart';

class HistoryApi {
  HistoryApi._();

  static Future<List<HistoryRecord>> fetchList({bool showError = false}) {
    return DioClient.instance.get<List<HistoryRecord>>(
      ApiPaths.historyList,
      decoder: (data) => _readList(data)
          .map(HistoryRecord.fromJson)
          .where((record) => record.drama?.id != 0)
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

  static List<dynamic> _readList(dynamic data) {
    if (data is List) {
      return data;
    }
    final json = JsonReader.mapOf(data);
    final picked = JsonReader.pick(json, const [
      'list',
      'records',
      'items',
      'rows',
      'data',
    ]);
    return JsonReader.listOf(picked);
  }
}
