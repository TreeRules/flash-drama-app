import '../core/constants/app_constants.dart';
import '../core/network/dio_client.dart';
import '../models/drama_model.dart';
import '../models/episode_model.dart';
import '../models/home_data.dart';
import '../models/page_data.dart';
import '../utils/data_converter.dart';
import 'api_paths.dart';

class DramaApi {
  DramaApi._();

  static Future<HomeData> fetchHome({bool showLoading = false}) {
    return DioClient.instance.get<HomeData>(
      ApiPaths.dramaHome,
      decoder: HomeData.fromJson,
      showLoading: showLoading,
    );
  }

  static Future<PageData<DramaModel>> fetchList({
    int pageNum = 1,
    int pageSize = AppConstants.defaultPageSize,
    int? categoryId,
    String? keyword,
    Map<String, dynamic>? filters,
    bool showLoading = false,
    bool showError = true,
  }) {
    return DioClient.instance.get<PageData<DramaModel>>(
      ApiPaths.dramaList,
      queryParameters: DataConverter.cleanParams({
        'pageNum': pageNum,
        'pageSize': pageSize,
        'categoryId': categoryId,
        'keyword': keyword,
        ...?filters,
      }),
      decoder: (data) => PageData.fromJson(data, DramaModel.fromJson),
      showLoading: showLoading,
      showError: showError,
    );
  }

  static Future<PageData<DramaModel>> fetchHotList({
    int pageNum = 1,
    int pageSize = AppConstants.defaultPageSize,
    bool showLoading = false,
    bool showError = true,
  }) {
    return DioClient.instance.get<PageData<DramaModel>>(
      ApiPaths.dramaList,
      queryParameters: {
        'recommendFlag': 1,
        'pageNum': pageNum,
        'pageSize': pageSize,
      },
      decoder: (data) => PageData.fromJson(data, DramaModel.fromJson),
      showLoading: showLoading,
      showError: showError,
    );
  }

  static Future<DramaModel> fetchDetail(
    int dramaId, {
    bool showLoading = false,
  }) {
    return DioClient.instance.get<DramaModel>(
      ApiPaths.dramaDetail(dramaId),
      decoder: DramaModel.fromJson,
      showLoading: showLoading,
    );
  }

  static Future<List<EpisodeModel>> fetchEpisodes(
    int dramaId, {
    bool showLoading = false,
  }) {
    return DioClient.instance.get<List<EpisodeModel>>(
      ApiPaths.dramaEpisodes(dramaId),
      decoder: (data) => (data as List? ?? const [])
          .map(EpisodeModel.fromJson)
          .toList(growable: false),
      showLoading: showLoading,
    );
  }

  static Future<EpisodeModel> fetchEpisodePlay({
    required int dramaId,
    required int episodeId,
    bool showLoading = false,
  }) {
    return DioClient.instance.get<EpisodeModel>(
      ApiPaths.episodePlay(dramaId, episodeId),
      decoder: EpisodeModel.fromJson,
      showLoading: showLoading,
    );
  }
}
