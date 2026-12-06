import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/channel.dart';
import 'demo_source.dart';
import 'playlist_parser.dart';

class AppState extends ChangeNotifier {
  final List<Source> sources = [];
  final Map<String, List<Channel>> _bySource = {};
  final Map<String, String> errors = {};
  final Set<String> _favs = {};
  bool securityWarn = false;
  bool loading = false;
  late SharedPreferences _prefs;

  List<Channel> get channels => [
        for (final s in sources) ...?_bySource[s.id],
      ];

  List<String> get groups =>
      channels.map((c) => c.group).toSet().toList()..sort();

  bool isFavorite(Channel c) => _favs.contains(c.id);

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    for (final r in _prefs.getStringList('sources') ?? const <String>[]) {
      try {
        sources.add(Source.fromJson(jsonDecode(r) as Map<String, dynamic>));
      } catch (_) {}
    }
    if (!(_prefs.getBool('seeded') ?? false)) {
      await _prefs.setBool('seeded', true);
      if (sources.isEmpty) {
        sources.add(Source(
            id: 'demo',
            name: 'Demo (test yayınları)',
            kind: 'text',
            value: demoM3u));
        await _saveSources();
      }
    }
    _favs.addAll(_prefs.getStringList('favorites') ?? const <String>[]);
    securityWarn = _prefs.getBool('securityWarn') ?? false;
    refreshAll(); // beklenmez; arayüz yüklenirken kanallar dolar
  }

  Future<void> refreshAll() async {
    loading = true;
    notifyListeners();
    await Future.wait(sources.map(_loadSource));
    loading = false;
    notifyListeners();
  }

  Future<void> addSource(String name, String kind, String value) async {
    final s = Source(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.isEmpty ? 'Kaynak ${sources.length + 1}' : name,
      kind: kind,
      value: value,
    );
    sources.add(s);
    await _saveSources();
    await _loadSource(s);
  }

  Future<void> removeSource(Source s) async {
    sources.remove(s);
    _bySource.remove(s.id);
    errors.remove(s.id);
    await _saveSources();
    notifyListeners();
  }

  Future<void> toggleFavorite(Channel c) async {
    if (!_favs.add(c.id)) _favs.remove(c.id);
    await _prefs.setStringList('favorites', _favs.toList());
    notifyListeners();
  }

  Future<void> setSecurityWarn(bool v) async {
    securityWarn = v;
    await _prefs.setBool('securityWarn', v);
    notifyListeners();
  }

  Future<void> _saveSources() => _prefs.setStringList(
      'sources', sources.map((s) => jsonEncode(s.toJson())).toList());

  Future<void> _loadSource(Source s) async {
    try {
      final text = s.kind == 'url' ? await _fetch(s.value) : s.value;
      _bySource[s.id] = parsePlaylist(text, sourceId: s.id);
      errors.remove(s.id);
    } catch (e) {
      errors[s.id] = e.toString();
      _bySource[s.id] = [];
    }
    notifyListeners();
  }

  Future<String> _fetch(String url) async {
    final r = await http
        .get(Uri.parse(url), headers: {'User-Agent': 'OpenStream/1.0'})
        .timeout(const Duration(seconds: 30));
    if (r.statusCode != 200) throw Exception('HTTP ${r.statusCode}');
    return utf8.decode(r.bodyBytes, allowMalformed: true);
  }
}
