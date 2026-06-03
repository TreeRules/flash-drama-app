import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../models/drama_model.dart';
import '../utils/cache_util.dart';

class LikeProvider extends ChangeNotifier {
  final List<DramaModel> _likes = [];
  final Set<int> _likeIds = {};

  List<DramaModel> get likes => List.unmodifiable(_likes);

  bool isLiked(int dramaId) => _likeIds.contains(dramaId);

  void initialize() {
    final list = CacheUtil.readDramaList(AppConstants.likeListKey);
    _likes
      ..clear()
      ..addAll(list);
    _likeIds
      ..clear()
      ..addAll(list.map((item) => item.id).where((id) => id > 0));
    notifyListeners();
  }

  void toggle(DramaModel drama) {
    if (drama.id <= 0) {
      return;
    }
    if (_likeIds.contains(drama.id)) {
      _likeIds.remove(drama.id);
      _likes.removeWhere((item) => item.id == drama.id);
    } else {
      _likeIds.add(drama.id);
      _likes.removeWhere((item) => item.id == drama.id);
      _likes.insert(0, drama);
    }
    CacheUtil.saveDramaList(AppConstants.likeListKey, _likes);
    notifyListeners();
  }
}
