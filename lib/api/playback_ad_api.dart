import '../core/network/dio_client.dart';
import '../models/playback_ad_model.dart';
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
      decoder: (data) => (data as List? ?? const [])
          .map(PlaybackAdModel.fromJson)
          .where((ad) => ad.hasMedia)
          .toList(growable: false),
      showLoading: false,
      showError: false,
    );
  }
}
