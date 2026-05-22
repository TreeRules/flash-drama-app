import 'package:flutter/foundation.dart';

import '../api/category_api.dart';
import '../models/category_model.dart';

class CategoryProvider extends ChangeNotifier {
  final List<CategoryModel> _categories = [];
  int? _selectedCategoryId;
  bool _loading = false;

  List<CategoryModel> get categories => List.unmodifiable(_categories);
  int? get selectedCategoryId => _selectedCategoryId;
  bool get loading => _loading;

  Future<void> loadCategories() async {
    _loading = true;
    notifyListeners();
    try {
      final list = await CategoryApi.fetchList();
      _categories
        ..clear()
        ..addAll(list);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void selectCategory(int? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }
}
