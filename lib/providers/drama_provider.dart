import 'package:flutter/foundation.dart';

import '../api/drama_api.dart';
import '../core/constants/app_constants.dart';
import '../models/drama_model.dart';
import '../models/home_data.dart';

const Object _categoryUnset = Object();

class DramaProvider extends ChangeNotifier {
  HomeData _homeData = const HomeData();
  final List<DramaModel> _dramas = [];
  bool _loading = false;
  bool _refreshing = false;
  bool _hasMore = true;
  int _pageNum = 1;
  int? _categoryId;
  String _keyword = '';

  HomeData get homeData => _homeData;
  List<DramaModel> get dramas => List.unmodifiable(_dramas);
  bool get loading => _loading;
  bool get refreshing => _refreshing;
  bool get hasMore => _hasMore;
  int? get categoryId => _categoryId;
  String get keyword => _keyword;

  Future<void> loadInitial() async {
    _loading = true;
    notifyListeners();
    try {
      await Future.wait([loadHome(), refreshList(silent: true)]);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> loadHome({bool showLoading = false}) async {
    _homeData = await DramaApi.fetchHome(showLoading: showLoading);
    notifyListeners();
  }

  Future<void> refreshList({
    Object? categoryId = _categoryUnset,
    String? keyword,
    Map<String, dynamic>? filters,
    bool silent = false,
  }) async {
    if (categoryId != _categoryUnset) {
      _categoryId = categoryId as int?;
    }
    if (keyword != null) {
      _keyword = keyword;
    }
    _pageNum = 1;
    _refreshing = true;
    if (!silent) {
      notifyListeners();
    }
    try {
      final page = await DramaApi.fetchList(
        pageNum: _pageNum,
        pageSize: AppConstants.defaultPageSize,
        categoryId: _categoryId,
        keyword: _keyword,
        filters: filters,
      );
      _dramas
        ..clear()
        ..addAll(page.list);
      _hasMore = page.hasMore;
    } finally {
      _refreshing = false;
      notifyListeners();
    }
  }

  Future<void> loadMore({Map<String, dynamic>? filters}) async {
    if (!_hasMore || _refreshing || _loading) {
      return;
    }
    _pageNum++;
    final page = await DramaApi.fetchList(
      pageNum: _pageNum,
      pageSize: AppConstants.defaultPageSize,
      categoryId: _categoryId,
      keyword: _keyword,
      filters: filters,
    );
    _dramas.addAll(page.list);
    _hasMore = page.hasMore;
    notifyListeners();
  }

  Future<DramaModel> fetchDetail(int dramaId) {
    return DramaApi.fetchDetail(dramaId, showLoading: true);
  }
}
