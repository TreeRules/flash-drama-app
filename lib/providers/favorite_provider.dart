import 'package:flutter/foundation.dart';

import '../api/favorite_api.dart';
import '../core/constants/app_constants.dart';
import '../models/drama_model.dart';
import '../utils/cache_util.dart';

class FavoriteProvider extends ChangeNotifier {
  final List<DramaModel> _favorites = [];
  final Set<int> _favoriteIds = {};
  bool _loading = false;

  List<DramaModel> get favorites => List.unmodifiable(_favorites);
  bool get loading => _loading;

  bool isFavorite(int dramaId) => _favoriteIds.contains(dramaId);

  void initialize() {
    _restoreLocalFavorites();
    notifyListeners();
  }

  Future<void> loadFavorites() async {
    _restoreLocalFavorites();
    _loading = true;
    notifyListeners();
    try {
      final list = await FavoriteApi.fetchList();
      if (list.isNotEmpty) {
        _mergeFavorites(list);
        await _saveLocalFavorites();
      }
    } catch (_) {
      // Keep local favorites when the backend is unavailable.
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> toggle(DramaModel drama) async {
    if (drama.id <= 0) {
      return;
    }
    final next = !_favoriteIds.contains(drama.id);
    if (next) {
      _favoriteIds.add(drama.id);
      _favorites.removeWhere((item) => item.id == drama.id);
      _favorites.insert(0, drama);
    } else {
      _favoriteIds.remove(drama.id);
      _favorites.removeWhere((item) => item.id == drama.id);
    }
    await _saveLocalFavorites();
    notifyListeners();
    try {
      await FavoriteApi.toggle(dramaId: drama.id, favorite: next);
    } catch (_) {
      // The local state is the source of truth until backend sync succeeds.
    }
  }

  void _restoreLocalFavorites() {
    final list = CacheUtil.readDramaList(AppConstants.favoriteListKey);
    if (list.isEmpty) {
      return;
    }
    _favorites
      ..clear()
      ..addAll(list);
    _favoriteIds
      ..clear()
      ..addAll(list.map((item) => item.id).where((id) => id > 0));
  }

  void _mergeFavorites(List<DramaModel> list) {
    for (final drama in list.reversed) {
      if (drama.id <= 0 || _favoriteIds.contains(drama.id)) {
        continue;
      }
      _favoriteIds.add(drama.id);
      _favorites.insert(0, drama);
    }
  }

  Future<void> _saveLocalFavorites() {
    return CacheUtil.saveDramaList(AppConstants.favoriteListKey, _favorites);
  }
}
