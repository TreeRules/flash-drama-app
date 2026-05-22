import '../core/network/dio_client.dart';
import '../models/category_model.dart';
import 'api_paths.dart';

class CategoryApi {
  CategoryApi._();

  static Future<List<CategoryModel>> fetchList({bool showLoading = false}) {
    return DioClient.instance.get<List<CategoryModel>>(
      ApiPaths.categoryList,
      decoder: (data) => (data as List? ?? const [])
          .map(CategoryModel.fromJson)
          .toList(growable: false),
      showLoading: showLoading,
    );
  }
}
