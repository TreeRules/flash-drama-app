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
  final int sortWeight;
  final double score;
  final int heatScore;
  final int playCount;
  final int favoriteCount;
  final int unlockCount;
  final int adFree;
  final DateTime? publishedAt;
  final List<EpisodeModel> episodes;

  String get displayTitle => title.isNotEmpty ? title : '未命名短剧';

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
      title: JsonReader.string(json, const [
        'title',
        'name',
        'dramaName',
        '剧名',
      ]),
      subtitle: JsonReader.string(json, const ['subtitle', 'subTitle']),
      summary: JsonReader.string(json, const [
        'summary',
        'intro',
        'description',
        '简介',
      ]),
      categoryId: _categoryId(json, categoryJson),
      categoryName: _categoryName(json, categoryJson),
      coverUrl: JsonReader.string(json, const [
        'coverUrl',
        'cover',
        'poster',
        '封面图',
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
        '总集数',
      ]),
      publishedEpisodeCount: JsonReader.intValue(json, const [
        'publishedEpisodeCount',
        'published_episode_count',
        'episodeCount',
        '集数',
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
        '更新状态',
      ]),
      recommendFlag: JsonReader.intValue(json, const [
        'recommendFlag',
        'recommend_flag',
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
        '浏览量',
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
        '剧集列表',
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
    '分类id',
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
    '分类',
    '分类名',
  ]);
  if (directName.isNotEmpty) {
    return directName;
  }
  return JsonReader.string(categoryJson, const ['name', 'categoryName', '分类名']);
}
