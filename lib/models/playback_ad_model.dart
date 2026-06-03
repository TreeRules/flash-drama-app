import '../utils/json_reader.dart';

class PlaybackAdModel {
  const PlaybackAdModel({
    this.id = 0,
    this.placementId = 0,
    this.title = '',
    this.mediaType = '',
    this.mediaUrl = '',
    this.jumpUrl = '',
    this.triggerSecond = 0,
    this.displaySeconds = 5,
    this.forcePlaySeconds,
    this.sortWeight = 0,
  });

  final int id;
  final int placementId;
  final String title;
  final String mediaType;
  final String mediaUrl;
  final String jumpUrl;
  final int triggerSecond;
  final int displaySeconds;
  final int? forcePlaySeconds;
  final int sortWeight;

  bool get isVideo => mediaType.toUpperCase() == 'VIDEO';

  bool get hasMedia => mediaUrl.trim().isNotEmpty;

  int get safeDisplaySeconds => displaySeconds <= 0 ? 5 : displaySeconds;

  String get displayTitle => title.trim().isEmpty ? '广告' : title.trim();

  factory PlaybackAdModel.fromJson(dynamic value) {
    final json = JsonReader.mapOf(value);
    final forcePlayValue = JsonReader.pick(json, const [
      'forcePlaySeconds',
      'force_play_seconds',
      'forceSeconds',
      'force_seconds',
    ]);
    return PlaybackAdModel(
      id: JsonReader.intValue(json, const [
        'id',
        'adId',
        'ad_id',
        'advertId',
        'advert_id',
        'advertisementId',
        'materialId',
      ]),
      placementId: JsonReader.intValue(json, const [
        'placementId',
        'placement_id',
        'positionId',
        'position_id',
      ]),
      title: JsonReader.string(json, const [
        'title',
        'name',
        'adTitle',
        'ad_title',
        'advertTitle',
        'advert_title',
      ]),
      mediaType: JsonReader.string(json, const [
        'mediaType',
        'media_type',
        'type',
        'materialType',
      ]),
      mediaUrl: JsonReader.string(json, const [
        'mediaUrl',
        'media_url',
        'imageUrl',
        'image_url',
        'videoUrl',
        'video_url',
        'materialUrl',
        'material_url',
        'creativeUrl',
        'creative_url',
        'url',
      ]),
      jumpUrl: JsonReader.string(json, const [
        'jumpUrl',
        'jump_url',
        'linkUrl',
        'link_url',
        'targetUrl',
        'target_url',
        'redirectUrl',
        'redirect_url',
      ]),
      triggerSecond: JsonReader.intValue(json, const [
        'triggerSecond',
        'trigger_seconds',
        'triggerAt',
        'trigger_at',
        'positionSecond',
        'position_second',
        'startSecond',
        'start_second',
      ]),
      displaySeconds: JsonReader.intValue(
        json,
        const [
          'displaySeconds',
          'display_seconds',
          'durationSeconds',
          'duration_seconds',
          'showSeconds',
          'show_seconds',
        ],
        fallback: 5,
      ),
      forcePlaySeconds: forcePlayValue == null
          ? null
          : int.tryParse(forcePlayValue.toString()),
      sortWeight: JsonReader.intValue(json, const [
        'sortWeight',
        'sort_weight',
      ]),
    );
  }
}
