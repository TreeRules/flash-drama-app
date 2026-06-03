import 'package:flutter/foundation.dart';

import '../api/category_api.dart';
import '../models/category_model.dart';

class CategoryProvider extends ChangeNotifier {
  static const List<String> visibleCategoryNames = [
    '\u7231\u60c5',
    '\u590d\u4ec7',
    '\u8c6a\u95e8',
    '\u9006\u88ad',
    '\u5bb6\u5ead',
    '\u5947\u5e7b',
  ];

  static const List<CategoryModel> _fallbackVisibleCategories = [
    CategoryModel(id: 1, name: '\u7231\u60c5'),
    CategoryModel(id: 2, name: '\u590d\u4ec7'),
    CategoryModel(id: 3, name: '\u8c6a\u95e8'),
    CategoryModel(id: 4, name: '\u9006\u88ad'),
    CategoryModel(id: 5, name: '\u5bb6\u5ead'),
    CategoryModel(id: 6, name: '\u5947\u5e7b'),
  ];

  final List<CategoryModel> _categories = [];
  int? _selectedCategoryId;
  bool _loading = false;
  bool _loaded = false;

  List<CategoryModel> get categories => List.unmodifiable(_categories);
  List<CategoryModel> get visibleCategories {
    if (_categories.isEmpty) {
      return _fallbackVisibleCategories;
    }

    return [
      for (var i = 0; i < visibleCategoryNames.length; i++)
        _categoryByName(visibleCategoryNames[i]) ??
            _fallbackVisibleCategories[i],
    ];
  }

  int? get selectedCategoryId => _selectedCategoryId;
  bool get loading => _loading;

  Future<void> loadCategories({bool force = false}) async {
    if (_loaded && !force) {
      return;
    }
    _loading = true;
    notifyListeners();
    try {
      final list = await CategoryApi.fetchList();
      _categories
        ..clear()
        ..addAll(list);
      _loaded = true;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void selectCategory(int? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  String categoryNameOf(int categoryId) {
    final backendCategory = _categoryById(categoryId);
    if (backendCategory != null && backendCategory.name.isNotEmpty) {
      return backendCategory.name;
    }

    final fallbackCategory = _categoryById(
      categoryId,
      categories: _fallbackVisibleCategories,
    );
    return fallbackCategory?.name ?? '';
  }

  CategoryModel? _categoryById(
    int categoryId, {
    List<CategoryModel>? categories,
  }) {
    for (final category in categories ?? _categories) {
      if (category.id == categoryId) {
        return category;
      }
    }
    return null;
  }

  CategoryModel? _categoryByName(String name) {
    for (final category in _categories) {
      if (category.name.trim() == name) {
        return category;
      }
    }
    return null;
  }

}
