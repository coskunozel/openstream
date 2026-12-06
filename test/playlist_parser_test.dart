import 'package:flutter_test/flutter_test.dart';
import 'package:openstream/services/playlist_parser.dart';

void main() {
  test('M3U ayrıştırma', () {
    const m3u = '''#EXTM3U
#EXTINF:-1 tvg-id="a" tvg-logo="http://x/logo.png" group-title="Haber, Gündem",Kanal A
#EXTVLCOPT:http-user-agent=Test/1.0
http://example.com/a.m3u8
#EXTINF:-1,Kanal B
http://example.com/b.m3u8
''';
    final ch = parsePlaylist(m3u);
    expect(ch.length, 2);
    expect(ch[0].name, 'Kanal A');
    expect(ch[0].group, 'Haber, Gündem');
    expect(ch[0].logo, 'http://x/logo.png');
    expect(ch[0].headers['User-Agent'], 'Test/1.0');
    expect(ch[1].group, 'Diğer');
  });

  test('JSON ayrıştırma', () {
    const j =
        '{"channels":[{"name":"X","url":"http://e/x.m3u8","group":"G","headers":{"Referer":"http://r"}}]}';
    final ch = parsePlaylist(j);
    expect(ch.single.name, 'X');
    expect(ch.single.headers['Referer'], 'http://r');
  });
}
