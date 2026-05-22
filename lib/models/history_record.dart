import '../utils/json_reader.dart';
import 'drama_model.dart';
import 'episode_model.dart';

class HistoryRecord {
  const HistoryRecord({
    this.id = 0,
    this.drama,
    this.episode,
    this.watchSeconds = 0,
    this.updatedAt,
  });

  final int id;
  final DramaModel? drama;
  final EpisodeModel? episode;
  final int watchSeconds;
  final DateTime? updatedAt;

  factory HistoryRecord.fromJson(dynamic value) {
    final json = JsonReader.mapOf(value);
    return HistoryRecord(
      id: JsonReader.intValue(json, const ['id']),
      drama: DramaModel.fromJson(
        JsonReader.pick(json, const ['drama', 'dramaInfo']) ?? json,
      ),
      episode: EpisodeModel.fromJson(
        JsonReader.pick(json, const ['episode', 'episodeInfo']) ?? json,
      ),
      watchSeconds: JsonReader.intValue(json, const [
        'watchSeconds',
        'watch_seconds',
        'progress',
      ]),
      updatedAt: JsonReader.dateTime(json, const [
        'updatedAt',
        'updated_at',
        'watchAt',
      ]),
    );
  }
}
