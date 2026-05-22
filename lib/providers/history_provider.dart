import 'package:flutter/foundation.dart';

import '../api/history_api.dart';
import '../models/history_record.dart';

class HistoryProvider extends ChangeNotifier {
  final List<HistoryRecord> _records = [];
  bool _loading = false;

  List<HistoryRecord> get records => List.unmodifiable(_records);
  bool get loading => _loading;

  Future<void> loadHistory() async {
    _loading = true;
    notifyListeners();
    try {
      final list = await HistoryApi.fetchList();
      _records
        ..clear()
        ..addAll(list);
    } catch (_) {
      // 预留接口尚未实现时保持空列表。
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
