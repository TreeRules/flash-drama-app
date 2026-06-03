import 'package:flash_drama_app/models/drama_model.dart';
import 'package:flash_drama_app/api/playback_ad_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('DramaModel reads backend fields', () {
    final drama = DramaModel.fromJson({
      'id': 7,
      'title': 'Demo',
      'coverUrl': 'https://example.com/cover.jpg',
      'publishedEpisodeCount': 24,
      'playCount': 12000,
    });

    expect(drama.id, 7);
    expect(drama.displayTitle, 'Demo');
    expect(drama.displayEpisodeCount, 24);
    expect(drama.playCount, 12000);
  });

  test('DramaModel avoids generic short drama title', () {
    final drama = DramaModel.fromJson({
      'id': 8,
      'title': '短剧',
      'subtitle': '财神请归位',
    });

    expect(drama.displayTitle, '财神请归位');
  });

  test('PlaybackAdApi reads wrapped backend lists', () {
    final ads = PlaybackAdApi.parsePlaybackAds({
      'records': [
        {
          'advertId': 12,
          'advertTitle': 'Ad Demo',
          'materialType': 'IMAGE',
          'materialUrl': 'https://example.com/ad.jpg',
          'redirectUrl': 'https://example.com',
          'positionSecond': 3,
          'showSeconds': 8,
        },
        {'advertId': 13, 'advertTitle': 'No media'},
      ],
    });

    expect(ads, hasLength(1));
    expect(ads.first.id, 12);
    expect(ads.first.displayTitle, 'Ad Demo');
    expect(ads.first.mediaUrl, 'https://example.com/ad.jpg');
    expect(ads.first.jumpUrl, 'https://example.com');
    expect(ads.first.triggerSecond, 3);
    expect(ads.first.safeDisplaySeconds, 8);
  });

  test('PlaybackAdApi reads nested data lists', () {
    final ads = PlaybackAdApi.parsePlaybackAds({
      'data': {
        'list': [
          {
            'adId': 9,
            'adTitle': 'Nested',
            'mediaUrl': 'https://example.com/nested.mp4',
            'mediaType': 'VIDEO',
          },
        ],
      },
    });

    expect(ads, hasLength(1));
    expect(ads.first.id, 9);
    expect(ads.first.isVideo, isTrue);
  });
}
