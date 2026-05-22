import '../core/network/dio_client.dart';
import '../models/drama_model.dart';
import 'api_paths.dart';

class FavoriteApi {
  FavoriteApi._();

  static Future<List<DramaModel>> fetchList({bool showError = false}) {
    return DioClient.instance.get<List<DramaModel>>(
      ApiPaths.favoriteList,
      decoder: (data) => (data as List? ?? const [])
          .map(DramaModel.fromJson)
          .toList(growable: false),
      showError: showError,
    );
  }

  static Future<void> toggle({required int dramaId, required bool favorite}) {
    return DioClient.instance.post<void>(
      ApiPaths.favoriteToggle,
      data: {'dramaId': dramaId, 'favorite': favorite},
      decoder: (_) {},
      showError: false,
    );
  }
}
