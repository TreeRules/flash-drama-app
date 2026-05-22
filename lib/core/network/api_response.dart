import '../../utils/json_reader.dart';

class ApiResponse<T> {
  const ApiResponse({required this.code, required this.msg, this.data});

  final int code;
  final String msg;
  final T? data;

  factory ApiResponse.fromJson(dynamic value) {
    final json = JsonReader.mapOf(value);
    return ApiResponse<T>(
      code: JsonReader.intValue(json, const ['code', 'status']),
      msg: JsonReader.string(json, const [
        'msg',
        'message',
      ], fallback: 'success'),
      data: JsonReader.pick(json, const ['data', 'result']) as T?,
    );
  }
}
