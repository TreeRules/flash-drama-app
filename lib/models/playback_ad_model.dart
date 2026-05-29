import '../utils/json_reader.dart';

class PlaybackAdModel {
  const PlaybackAdModel({
    this.id = 0,
    this.title = '',
    this.mediaType = '',
    this.mediaUrl = '',
    this.jumpUrl = '',
    this.triggerSecond = 0,
    this.displaySeconds = 5,
    this.sortWeight = 0,
  });

  final int id;
  final String title;
  final String mediaType;
  final String mediaUrl;
  final String jumpUrl;
  final int triggerSecond;
  final int displaySeconds;
  final int sortWeight;

  bool get isVideo => mediaType.toUpperCase() == 'VIDEO';

  bool get hasMedia => mediaUrl.trim().isNotEmpty;

  int get safeDisplaySeconds => displaySeconds <= 0 ? 5 : displaySeconds;

  String get displayTitle => title.trim().isEmpty ? '广告' : title.trim();

  factory PlaybackAdModel.fromJson(dynamic value) {
    final json = JsonReader.mapOf(value);
    return PlaybackAdModel(
      id: JsonReader.intValue(json, const ['id', 'adId', 'ad_id']),
      title: JsonReader.string(json, const ['title', 'name', 'adTitle']),
      mediaType: JsonReader.string(json, const ['mediaType', 'type']),
      mediaUrl: JsonReader.string(json, const [
        'mediaUrl',
        'media_url',
        'imageUrl',
        'videoUrl',
        'url',
      ]),
      jumpUrl: JsonReader.string(json, const [
        'jumpUrl',
        'jump_url',
        'linkUrl',
        'targetUrl',
      ]),
      triggerSecond: JsonReader.intValue(json, const [
        'triggerSecond',
        'trigger_seconds',
        'triggerAt',
      ]),
      displaySeconds: JsonReader.intValue(
        json,
        const ['displaySeconds', 'display_seconds'],
        fallback: 5,
      ),
      sortWeight: JsonReader.intValue(json, const [
        'sortWeight',
        'sort_weight',
      ]),
    );
  }
}
