import '../utils/json_reader.dart';

class PageData<T> {
  const PageData({
    this.total = 0,
    this.pageNum = 1,
    this.pageSize = 10,
    this.pages = 0,
    this.list = const [],
  });

  final int total;
  final int pageNum;
  final int pageSize;
  final int pages;
  final List<T> list;

  bool get hasMore => pageNum < pages || list.length < total;

  factory PageData.fromJson(dynamic value, T Function(dynamic item) fromJson) {
    final json = JsonReader.mapOf(value);
    final rawList = JsonReader.listOf(
      JsonReader.pick(json, const ['list', 'records', 'items', 'rows', 'data']),
    );
    return PageData<T>(
      total: JsonReader.intValue(json, const ['total']),
      pageNum: JsonReader.intValue(json, const [
        'pageNum',
        'page',
        'current',
      ], fallback: 1),
      pageSize: JsonReader.intValue(json, const [
        'pageSize',
        'size',
      ], fallback: rawList.length),
      pages: JsonReader.intValue(json, const ['pages', 'totalPages']),
      list: rawList.map(fromJson).toList(growable: false),
    );
  }
}
