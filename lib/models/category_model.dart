import '../utils/json_reader.dart';

class CategoryModel {
  const CategoryModel({
    this.id = 0,
    this.parentId = 0,
    this.name = '',
    this.code = '',
    this.coverUrl = '',
    this.sortWeight = 0,
    this.status = 0,
    this.createdAt,
  });

  final int id;
  final int parentId;
  final String name;
  final String code;
  final String coverUrl;
  final int sortWeight;
  final int status;
  final DateTime? createdAt;

  factory CategoryModel.fromJson(dynamic value) {
    final json = JsonReader.mapOf(value);
    return CategoryModel(
      id: JsonReader.intValue(json, const ['id', 'categoryId', '分类id']),
      parentId: JsonReader.intValue(json, const ['parentId', 'parent_id']),
      name: JsonReader.string(json, const ['name', 'categoryName', '分类名']),
      code: JsonReader.string(json, const ['code']),
      coverUrl: JsonReader.string(json, const [
        'coverUrl',
        'cover_url',
        'cover',
      ]),
      sortWeight: JsonReader.intValue(json, const [
        'sortWeight',
        'sort_weight',
      ]),
      status: JsonReader.intValue(json, const ['status']),
      createdAt: JsonReader.dateTime(json, const ['createdAt', 'created_at']),
    );
  }
}
