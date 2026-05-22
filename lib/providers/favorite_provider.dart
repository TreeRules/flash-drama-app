import 'package:flutter/foundation.dart';

import '../api/favorite_api.dart';
import '../models/drama_model.dart';

class FavoriteProvider extends ChangeNotifier {
  final List<DramaModel> _favorites = [];
  final Set<int> _favoriteIds = {};
  bool _loading = false;

  List<DramaModel> get favorites => List.unmodifiable(_favorites);
  bool get loading => _loading;

  bool isFavorite(int dramaId) => _favoriteIds.contains(dramaId);

  Future<void> loadFavorites() async {
    _loading = true;
    notifyListeners();
    try {
      final list = await FavoriteApi.fetchList();
      _favorites
        ..clear()
        ..addAll(list);
      _favoriteIds
        ..clear()
        ..addAll(list.map((item) => item.id));
    } catch (_) {
      // 后端收藏接口未启用时，页面仍可先使用本地状态。
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> toggle(DramaModel drama) async {
    final next = !_favoriteIds.contains(drama.id);
    if (next) {
      _favoriteIds.add(drama.id);
      if (!_favorites.any((item) => item.id == drama.id)) {
        _favorites.insert(0, drama);
      }
    } else {
      _favoriteIds.remove(drama.id);
      _favorites.removeWhere((item) => item.id == drama.id);
    }
    notifyListeners();
    try {
      await FavoriteApi.toggle(dramaId: drama.id, favorite: next);
    } catch (_) {
      // 接口未接好时不打断前端交互，接入真实接口后这里会自动同步。
    }
  }
}
