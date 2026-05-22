class JsonReader {
  JsonReader._();

  static Map<String, dynamic> mapOf(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return value.map((key, data) => MapEntry(key.toString(), data));
    }
    return <String, dynamic>{};
  }

  static List<dynamic> listOf(dynamic value) {
    if (value is List) {
      return value;
    }
    return const [];
  }

  static dynamic pick(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      if (json.containsKey(key) && json[key] != null) {
        return json[key];
      }
      final snake = _camelToSnake(key);
      if (json.containsKey(snake) && json[snake] != null) {
        return json[snake];
      }
    }
    return null;
  }

  static String string(
    Map<String, dynamic> json,
    List<String> keys, {
    String fallback = '',
  }) {
    final value = pick(json, keys);
    if (value == null) {
      return fallback;
    }
    return value.toString();
  }

  static int intValue(
    Map<String, dynamic> json,
    List<String> keys, {
    int fallback = 0,
  }) {
    final value = pick(json, keys);
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static double doubleValue(
    Map<String, dynamic> json,
    List<String> keys, {
    double fallback = 0,
  }) {
    final value = pick(json, keys);
    if (value is double) {
      return value;
    }
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static bool boolValue(
    Map<String, dynamic> json,
    List<String> keys, {
    bool fallback = false,
  }) {
    final value = pick(json, keys);
    if (value is bool) {
      return value;
    }
    if (value is num) {
      return value != 0;
    }
    final text = value?.toString().toLowerCase();
    if (text == 'true' || text == '1' || text == 'yes') {
      return true;
    }
    if (text == 'false' || text == '0' || text == 'no') {
      return false;
    }
    return fallback;
  }

  static DateTime? dateTime(Map<String, dynamic> json, List<String> keys) {
    final value = pick(json, keys);
    if (value == null) {
      return null;
    }
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    return DateTime.tryParse(value.toString());
  }

  static List<T> modelList<T>(
    Map<String, dynamic> json,
    List<String> keys,
    T Function(Map<String, dynamic> item) fromJson,
  ) {
    return listOf(
      pick(json, keys),
    ).map((item) => fromJson(mapOf(item))).toList(growable: false);
  }

  static String _camelToSnake(String value) {
    return value.replaceAllMapped(
      RegExp(r'([A-Z])'),
      (match) => '_${match.group(0)!.toLowerCase()}',
    );
  }
}
