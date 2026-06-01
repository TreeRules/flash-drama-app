import '../utils/json_reader.dart';
import 'drama_model.dart';

class HomeData {
  const HomeData({
    this.recommendList = const [],
    this.hotList = const [],
    this.latestList = const [],
  });

  final List<DramaModel> recommendList;
  final List<DramaModel> hotList;
  final List<DramaModel> latestList;

  factory HomeData.fromJson(dynamic value) {
    final json = JsonReader.mapOf(value);
    return HomeData(
      recommendList: JsonReader.modelList(json, const [
        'todayRecommendList',
        'recommendList',
        'recommend_list',
        'bannerList',
      ], DramaModel.fromJson),
      hotList: JsonReader.modelList(json, const [
        'hotList',
        'hot_list',
      ], DramaModel.fromJson),
      latestList: JsonReader.modelList(json, const [
        'latestList',
        'latest_list',
        'newList',
      ], DramaModel.fromJson),
    );
  }
}
