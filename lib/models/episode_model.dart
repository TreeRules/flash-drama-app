import '../utils/json_reader.dart';

class EpisodeModel {
  const EpisodeModel({
    this.id = 0,
    this.dramaId = 0,
    this.episodeNo = 0,
    this.title = '',
    this.summary = '',
    this.coverUrl = '',
    this.videoUrl = '',
    this.playUrl = '',
    this.durationSeconds = 0,
    this.accessType = 0,
    this.coinPrice = 0,
    this.supportMember = 0,
    this.adFree = 0,
    this.publishedAt,
  });

  final int id;
  final int dramaId;
  final int episodeNo;
  final String title;
  final String summary;
  final String coverUrl;
  final String videoUrl;
  final String playUrl;
  final int durationSeconds;
  final int accessType;
  final int coinPrice;
  final int supportMember;
  final int adFree;
  final DateTime? publishedAt;

  String get playableUrl => playUrl.isNotEmpty ? playUrl : videoUrl;

  String get displayTitle => title.isNotEmpty ? title : '第$episodeNo集';

  factory EpisodeModel.fromJson(dynamic value) {
    final json = JsonReader.mapOf(value);
    return EpisodeModel(
      id: JsonReader.intValue(json, const [
        'id',
        'episodeId',
        'episode_id',
        '选集id',
      ]),
      dramaId: JsonReader.intValue(json, const [
        'dramaId',
        'drama_id',
        'shortDramaId',
      ]),
      episodeNo: JsonReader.intValue(json, const [
        'episodeNo',
        'episode_no',
        'episodeIndex',
        '集数',
      ]),
      title: JsonReader.string(json, const [
        'title',
        'episodeTitle',
        'name',
        '剧集标题',
      ]),
      summary: JsonReader.string(json, const [
        'summary',
        'intro',
        'description',
        '简介',
      ]),
      coverUrl: JsonReader.string(json, const [
        'coverUrl',
        'cover',
        'poster',
        '封面图',
      ]),
      videoUrl: JsonReader.string(json, const [
        'videoUrl',
        'mediaUrl',
        'video_url',
        'media_url',
        'url',
        '播放地址',
      ]),
      playUrl: JsonReader.string(json, const [
        'playUrl',
        'play_url',
        'mediaUrl',
        'media_url',
        'm3u8Url',
        'mp4Url',
      ]),
      durationSeconds: JsonReader.intValue(json, const [
        'durationSeconds',
        'duration',
        'duration_seconds',
      ]),
      accessType: JsonReader.intValue(json, const [
        'accessType',
        'access_type',
      ]),
      coinPrice: JsonReader.intValue(json, const ['coinPrice', 'coin_price']),
      supportMember: JsonReader.intValue(json, const [
        'supportMember',
        'support_member',
      ]),
      adFree: JsonReader.intValue(json, const ['adFree', 'ad_free']),
      publishedAt: JsonReader.dateTime(json, const [
        'publishedAt',
        'published_at',
      ]),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'dramaId': dramaId,
      'episodeNo': episodeNo,
      'title': title,
      'summary': summary,
      'coverUrl': coverUrl,
      'videoUrl': videoUrl,
      'playUrl': playUrl,
      'durationSeconds': durationSeconds,
      'accessType': accessType,
      'coinPrice': coinPrice,
      'supportMember': supportMember,
      'adFree': adFree,
      'publishedAt': publishedAt?.toIso8601String(),
    };
  }
}
