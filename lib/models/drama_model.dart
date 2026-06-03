import '../utils/json_reader.dart';
import 'episode_model.dart';

class DramaModel {
  const DramaModel({
    this.id = 0,
    this.firstEpisodeId = 0,
    this.firstEpisodeNo = 0,
    this.title = '',
    this.subtitle = '',
    this.summary = '',
    this.categoryId = 0,
    this.categoryName = '',
    this.coverUrl = '',
    this.horizontalCoverUrl = '',
    this.actorNames = '',
    this.directorNames = '',
    this.totalEpisodeCount = 0,
    this.publishedEpisodeCount = 0,
    this.freeEpisodeCount = 0,
    this.defaultEpisodeCoin = 0,
    this.supportMember = 0,
    this.updateStatus = 0,
    this.recommendFlag = 0,
    this.hot = false,
    this.sortWeight = 0,
    this.score = 0,
    this.heatScore = 0,
    this.playCount = 0,
    this.favoriteCount = 0,
    this.unlockCount = 0,
    this.adFree = 0,
    this.publishedAt,
    this.episodes = const [],
  });

  final int id;
  final int firstEpisodeId;
  final int firstEpisodeNo;
  final String title;
  final String subtitle;
  final String summary;
  final int categoryId;
  final String categoryName;
  final String coverUrl;
  final String horizontalCoverUrl;
  final String actorNames;
  final String directorNames;
  final int totalEpisodeCount;
  final int publishedEpisodeCount;
  final int freeEpisodeCount;
  final int defaultEpisodeCoin;
  final int supportMember;
  final int updateStatus;
  final int recommendFlag;
  final bool hot;
  final int sortWeight;
  final double score;
  final int heatScore;
  final int playCount;
  final int favoriteCount;
  final int unlockCount;
  final int adFree;
  final DateTime? publishedAt;
  final List<EpisodeModel> episodes;

  String get displayTitle {
    final normalizedTitle = title.trim();
    if (normalizedTitle.isNotEmpty && !_isGenericTitle(normalizedTitle)) {
      return normalizedTitle;
    }
    final normalizedSubtitle = subtitle.trim();
    if (normalizedSubtitle.isNotEmpty && !_isGenericTitle(normalizedSubtitle)) {
      return normalizedSubtitle;
    }
    return normalizedTitle.isNotEmpty ? normalizedTitle : normalizedSubtitle;
  }

  int get displayEpisodeCount =>
      publishedEpisodeCount > 0 ? publishedEpisodeCount : totalEpisodeCount;

  factory DramaModel.fromJson(dynamic value) {
    final json = JsonReader.mapOf(value);
    final categoryJson = JsonReader.mapOf(
      JsonReader.pick(json, const ['category', 'categoryInfo']),
    );
    return DramaModel(
      id: JsonReader.intValue(json, const ['dramaId', 'id', 'shortDramaId']),
      firstEpisodeId: JsonReader.intValue(json, const [
        'firstEpisodeId',
        'first_episode_id',
        'episodeId',
      ]),
      firstEpisodeNo: JsonReader.intValue(json, const [
        'firstEpisodeNo',
        'first_episode_no',
        'episodeNo',
      ]),
      title: _title(json),
      subtitle: JsonReader.string(json, const ['subtitle', 'subTitle']),
      summary: JsonReader.string(json, const [
        'summary',
        'intro',
        'description',
        '\u7b80\u4ecb',
      ]),
      categoryId: _categoryId(json, categoryJson),
      categoryName: _categoryName(json, categoryJson),
      coverUrl: JsonReader.string(json, const [
        'coverUrl',
        'cover',
        'poster',
        '\u5c01\u9762\u56fe',
      ]),
      horizontalCoverUrl: JsonReader.string(json, const [
        'horizontalCoverUrl',
        'horizontal_cover_url',
        'wideCover',
      ]),
      actorNames: JsonReader.string(json, const [
        'actorNames',
        'actors',
        'actor',
      ]),
      directorNames: JsonReader.string(json, const [
        'directorNames',
        'director',
      ]),
      totalEpisodeCount: JsonReader.intValue(json, const [
        'totalEpisodeCount',
        'total_episode_count',
        'totalEpisodes',
        '\u603b\u96c6\u6570',
      ]),
      publishedEpisodeCount: JsonReader.intValue(json, const [
        'publishedEpisodeCount',
        'published_episode_count',
        'episodeCount',
        '\u96c6\u6570',
      ]),
      freeEpisodeCount: JsonReader.intValue(json, const [
        'freeEpisodeCount',
        'free_episode_count',
      ]),
      defaultEpisodeCoin: JsonReader.intValue(json, const [
        'defaultEpisodeCoin',
        'default_episode_coin',
      ]),
      supportMember: JsonReader.intValue(json, const [
        'supportMember',
        'support_member',
      ]),
      updateStatus: JsonReader.intValue(json, const [
        'updateStatus',
        'update_status',
      ]),
      recommendFlag: JsonReader.intValue(json, const [
        'recommendFlag',
        'recommend_flag',
      ]),
      hot: JsonReader.boolValue(json, const [
        'isHot',
        'is_hot',
        'hot',
        'hotFlag',
        'hot_flag',
        'hotDrama',
        'hot_drama',
        'isHotDrama',
        'is_hot_drama',
      ]),
      sortWeight: JsonReader.intValue(json, const [
        'sortWeight',
        'sort_weight',
      ]),
      score: JsonReader.doubleValue(json, const ['score', 'rate']),
      heatScore: JsonReader.intValue(json, const [
        'heatScore',
        'heat_score',
        'hot',
      ]),
      playCount: JsonReader.intValue(json, const [
        'playCount',
        'play_count',
        'viewCount',
        '\u6d4f\u89c8\u91cf',
      ]),
      favoriteCount: JsonReader.intValue(json, const [
        'favoriteCount',
        'favorite_count',
      ]),
      unlockCount: JsonReader.intValue(json, const [
        'unlockCount',
        'unlock_count',
      ]),
      adFree: JsonReader.intValue(json, const ['adFree', 'ad_free']),
      publishedAt: JsonReader.dateTime(json, const [
        'publishedAt',
        'published_at',
      ]),
      episodes: JsonReader.modelList(json, const [
        'episodes',
        'episodeList',
        '\u5267\u96c6\u5217\u8868',
      ], EpisodeModel.fromJson),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstEpisodeId': firstEpisodeId,
      'firstEpisodeNo': firstEpisodeNo,
      'title': title,
      'subtitle': subtitle,
      'summary': summary,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'coverUrl': coverUrl,
      'horizontalCoverUrl': horizontalCoverUrl,
      'actorNames': actorNames,
      'directorNames': directorNames,
      'totalEpisodeCount': totalEpisodeCount,
      'publishedEpisodeCount': publishedEpisodeCount,
      'freeEpisodeCount': freeEpisodeCount,
      'defaultEpisodeCoin': defaultEpisodeCoin,
      'supportMember': supportMember,
      'updateStatus': updateStatus,
      'recommendFlag': recommendFlag,
      'hot': hot,
      'sortWeight': sortWeight,
      'score': score,
      'heatScore': heatScore,
      'playCount': playCount,
      'favoriteCount': favoriteCount,
      'unlockCount': unlockCount,
      'adFree': adFree,
      'publishedAt': publishedAt?.toIso8601String(),
      'episodes': episodes.map((item) => item.toJson()).toList(),
    };
  }

  DramaModel copyWith({List<EpisodeModel>? episodes}) {
    return DramaModel(
      id: id,
      firstEpisodeId: firstEpisodeId,
      firstEpisodeNo: firstEpisodeNo,
      title: title,
      subtitle: subtitle,
      summary: summary,
      categoryId: categoryId,
      categoryName: categoryName,
      coverUrl: coverUrl,
      horizontalCoverUrl: horizontalCoverUrl,
      actorNames: actorNames,
      directorNames: directorNames,
      totalEpisodeCount: totalEpisodeCount,
      publishedEpisodeCount: publishedEpisodeCount,
      freeEpisodeCount: freeEpisodeCount,
      defaultEpisodeCoin: defaultEpisodeCoin,
      supportMember: supportMember,
      updateStatus: updateStatus,
      recommendFlag: recommendFlag,
      hot: hot,
      sortWeight: sortWeight,
      score: score,
      heatScore: heatScore,
      playCount: playCount,
      favoriteCount: favoriteCount,
      unlockCount: unlockCount,
      adFree: adFree,
      publishedAt: publishedAt,
      episodes: episodes ?? this.episodes,
    );
  }
}

int _categoryId(
  Map<String, dynamic> json,
  Map<String, dynamic> categoryJson,
) {
  final directId = JsonReader.intValue(json, const [
    'categoryId',
    'category_id',
    '\u5206\u7c7bid',
  ]);
  if (directId > 0) {
    return directId;
  }
  return JsonReader.intValue(categoryJson, const ['id', 'categoryId']);
}

String _categoryName(
  Map<String, dynamic> json,
  Map<String, dynamic> categoryJson,
) {
  final directName = JsonReader.string(json, const [
    'categoryName',
    'category_name',
    '\u5206\u7c7b',
    '\u5206\u7c7b\u540d',
  ]);
  if (directName.isNotEmpty) {
    return directName;
  }
  return JsonReader.string(categoryJson, const ['name', 'categoryName']);
}

String _title(Map<String, dynamic> json) {
  const titleKeys = [
    'title',
    'dramaName',
    'drama_name',
    'dramaTitle',
    'drama_title',
    'shortDramaName',
    'short_drama_name',
    'shortDramaTitle',
    'short_drama_title',
    'seriesName',
    'series_name',
    'displayName',
    'display_name',
    'showName',
    'show_name',
    'programName',
    'program_name',
    'shortName',
    'short_name',
    'shortTitle',
    'short_title',
    'playName',
    'play_name',
    'videoName',
    'video_name',
    'vodName',
    'vod_name',
    'titleName',
    'title_name',
    'shortPlayName',
    'short_play_name',
    'shortPlayTitle',
    'short_play_title',
    '\u5267\u540d',
    'name',
  ];
  final explicitTitle = _firstMeaningfulString(json, titleKeys);
  if (explicitTitle.isNotEmpty) {
    return explicitTitle;
  }
  final nestedDrama = JsonReader.mapOf(
    JsonReader.pick(json, const ['drama', 'dramaInfo', 'shortDrama']),
  );
  final nestedTitle = nestedDrama.isEmpty ? '' : _title(nestedDrama);
  if (nestedTitle.isNotEmpty) {
    return nestedTitle;
  }
  return '';
}

String _firstMeaningfulString(
  Map<String, dynamic> json,
  List<String> keys,
) {
  for (final key in keys) {
    final value = JsonReader.string(json, [key]).trim();
    if (value.isEmpty || _isGenericTitle(value)) {
      continue;
    }
    return value;
  }
  return '';
}

bool _isGenericTitle(String value) {
  final normalized = value.trim().toLowerCase();
  return normalized == '\u77ed\u5267' ||
      normalized == '\u77ed\u5287' ||
      normalized == 'drama' ||
      normalized == 'short drama' ||
      normalized == 'shortdrama';
}
