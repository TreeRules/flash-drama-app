import '../core/network/dio_client.dart';
import '../models/playback_ad_model.dart';
import '../utils/json_reader.dart';
import 'api_paths.dart';

class PlaybackAdApi {
  PlaybackAdApi._();

  static Future<List<PlaybackAdModel>> fetchPlaybackAds({
    required int dramaId,
    required int episodeId,
  }) {
    return DioClient.instance.get<List<PlaybackAdModel>>(
      ApiPaths.playbackAds,
      queryParameters: {'dramaId': dramaId, 'episodeId': episodeId},
      decoder: parsePlaybackAds,
      showLoading: false,
      showError: false,
    );
  }

  static List<PlaybackAdModel> parsePlaybackAds(dynamic data) {
    return _readAdList(data)
        .map(PlaybackAdModel.fromJson)
        .where((ad) => ad.hasMedia)
        .toList(growable: false);
  }

  static List<dynamic> _readAdList(dynamic data) {
    if (data is List) {
      return data;
    }
    final json = JsonReader.mapOf(data);
    final picked = JsonReader.pick(json, const [
      'list',
      'records',
      'items',
      'rows',
      'ads',
      'adList',
      'playbackAds',
      'data',
    ]);
    if (picked is List) {
      return picked;
    }
    if (picked != null) {
      return _readAdList(picked);
    }
    return const [];
  }
}
