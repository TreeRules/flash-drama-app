import '../l10n/app_text.dart';

class DataConverter {
  DataConverter._();

  static String countText(num value) {
    if (value >= 100000000) {
      return '${(value / 100000000).toStringAsFixed(1)}${AppText.cached('hundredMillionUnit')}';
    }
    if (value >= 10000) {
      return '${(value / 10000).toStringAsFixed(1)}${AppText.cached('tenThousandUnit')}';
    }
    return value.toStringAsFixed(0);
  }

  static String durationText(int seconds) {
    if (seconds <= 0) {
      return '--:--';
    }
    final minutes = seconds ~/ 60;
    final remain = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remain.toString().padLeft(2, '0')}';
  }

  static String updateStatusText(int status) {
    switch (status) {
      case 1:
        return AppText.cached('serializing');
      case 2:
        return AppText.cached('completed');
      default:
        return AppText.cached('updating');
    }
  }

  static Map<String, dynamic> cleanParams(Map<String, dynamic> params) {
    final copy = Map<String, dynamic>.from(params);
    copy.removeWhere((_, value) {
      if (value == null) {
        return true;
      }
      if (value is String && value.trim().isEmpty) {
        return true;
      }
      return false;
    });
    return copy;
  }
}
