import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/media/youtube.dart';

void main() {
  test('finds the video in every shape of YouTube link', () {
    const id = 'dQw4w9WgXcQ';
    for (final link in [
      'https://www.youtube.com/watch?v=$id',
      'https://youtube.com/watch?v=$id&t=42s',
      'http://m.youtube.com/watch?feature=share&v=$id',
      'https://youtu.be/$id',
      'https://youtu.be/$id?si=abc',
      'youtu.be/$id',
      'www.youtube.com/watch?v=$id',
      'https://www.youtube.com/embed/$id',
      'https://www.youtube-nocookie.com/embed/$id?rel=0',
      'https://www.youtube.com/shorts/$id',
      'https://www.youtube.com/live/$id',
      'https://www.youtube.com/v/$id',
      'https://music.youtube.com/watch?v=$id',
      '  https://www.youtube.com/watch?v=$id  ',
    ]) {
      expect(youtubeVideoId(link), id, reason: link);
    }
  });

  test('anything else is no YouTube video', () {
    for (final link in [
      null,
      '',
      'not a link',
      'https://vimeo.com/123456789',
      'https://example.com/watch?v=dQw4w9WgXcQ',
      'https://www.youtube.com/',
      'https://www.youtube.com/watch?v=short',
      'https://www.youtube.com/channel/UC1234567890',
      'https://youtu.be/',
      'ftp://youtu.be/dQw4w9WgXcQ',
      'https://www.youtube.com/@channel',
      'dQw4w9WgXcQ',
    ]) {
      expect(youtubeVideoId(link), isNull, reason: '$link');
    }
  });

  test('the preview picture comes from the video id', () {
    expect(
      youtubeThumbnailUrl('dQw4w9WgXcQ'),
      'https://img.youtube.com/vi/dQw4w9WgXcQ/hqdefault.jpg',
    );
    expect(
      youtubeThumbnailUrl('dQw4w9WgXcQ', small: true),
      'https://img.youtube.com/vi/dQw4w9WgXcQ/mqdefault.jpg',
    );
  });

  test('a link opens only when it is a web link', () {
    expect(webUri('example.com/a')!.toString(), 'https://example.com/a');
    expect(webUri('http://example.com')!.scheme, 'http');
    expect(webUri('mailto:someone@example.com'), isNull);
    expect(webUri('javascript://alert(1)'), isNull);
    expect(webUri('   '), isNull);
    expect(webUri('hello'), isNull);
    expect(webUri('ftp://example.com/a'), isNull);
    expect(
      webUri('youtu.be/dQw4w9WgXcQ').toString(),
      'https://youtu.be/dQw4w9WgXcQ',
    );
  });
}
