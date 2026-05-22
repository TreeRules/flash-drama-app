import 'package:flash_drama_app/models/drama_model.dart';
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
}
