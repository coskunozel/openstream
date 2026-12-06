class Channel {
  Channel({
    required this.name,
    required this.url,
    this.group = 'Diğer',
    this.logo,
    this.headers = const {},
    this.sourceId = '',
  }) : id = _fnv1a('$url|$name');

  final String id;
  final String name;
  final String url;
  final String group;
  final String? logo;
  final Map<String, String> headers;
  final String sourceId;

  /// Çalıştırmalar arasında kararlı kalan basit FNV-1a özeti (favoriler için).
  static String _fnv1a(String s) {
    var h = 0x811c9dc5;
    for (final c in s.codeUnits) {
      h ^= c;
      h = (h * 0x01000193) & 0xFFFFFFFF;
    }
    return h.toRadixString(16);
  }
}

class Source {
  Source({
    required this.id,
    required this.name,
    required this.kind, // 'url' | 'text'
    required this.value,
  });

  final String id;
  final String name;
  final String kind;
  final String value;

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'kind': kind, 'value': value};

  factory Source.fromJson(Map<String, dynamic> j) => Source(
        id: j['id'] as String,
        name: j['name'] as String,
        kind: j['kind'] as String,
        value: j['value'] as String,
      );
}
