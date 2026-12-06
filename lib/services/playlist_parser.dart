import 'dart:convert';

import '../models/channel.dart';

final RegExp _attrRe = RegExp(r'([\w-]+)="([^"]*)"');

/// İçeriği otomatik tanır: '{' veya '[' ile başlıyorsa JSON, değilse M3U.
List<Channel> parsePlaylist(String content, {String sourceId = ''}) {
  final text = content.replaceFirst('\uFEFF', '').trimLeft();
  if (text.startsWith('{') || text.startsWith('[')) {
    return parseJsonPlaylist(text, sourceId: sourceId);
  }
  return parseM3u(text, sourceId: sourceId);
}

List<Channel> parseM3u(String content, {String sourceId = ''}) {
  final out = <Channel>[];
  String? name;
  String? group;
  String? logo;
  var headers = <String, String>{};

  for (final raw in const LineSplitter().convert(content)) {
    final line = raw.trim();
    if (line.isEmpty) continue;

    if (line.startsWith('#EXTINF')) {
      final lastQuote = line.lastIndexOf('"');
      final comma = line.indexOf(',', lastQuote < 0 ? 0 : lastQuote);
      final meta = comma >= 0 ? line.substring(0, comma) : line;
      name = comma >= 0 ? line.substring(comma + 1).trim() : null;
      group = null;
      logo = null;
      headers = {};
      for (final m in _attrRe.allMatches(meta)) {
        final k = m.group(1)!.toLowerCase();
        final v = m.group(2)!;
        if (k == 'group-title') {
          group = v;
        } else if (k == 'tvg-logo') {
          logo = v;
        } else if (k == 'tvg-name' && (name == null || name.isEmpty)) {
          name = v;
        }
      }
    } else if (line.startsWith('#EXTGRP:')) {
      group = line.substring(8).trim();
    } else if (line.startsWith('#EXTVLCOPT:')) {
      final kv = line.substring(11);
      final i = kv.indexOf('=');
      if (i > 0) {
        final k = kv.substring(0, i).toLowerCase();
        final v = kv.substring(i + 1);
        if (k == 'http-user-agent') {
          headers['User-Agent'] = v;
        } else if (k == 'http-referrer' || k == 'http-referer') {
          headers['Referer'] = v;
        }
      }
    } else if (!line.startsWith('#')) {
      out.add(Channel(
        name: (name == null || name.isEmpty) ? line : name,
        url: line,
        group: (group == null || group.isEmpty) ? 'Diğer' : group,
        logo: logo,
        headers: Map.of(headers),
        sourceId: sourceId,
      ));
      name = null;
      group = null;
      logo = null;
      headers = {};
    }
  }
  return out;
}

/// Kabul edilen biçimler:
///  [ {"name":"..","url":"..","group":"..","logo":"..","headers":{..}}, ... ]
///  { "channels": [ ... ] }   (veya "items")
List<Channel> parseJsonPlaylist(String content, {String sourceId = ''}) {
  final data = jsonDecode(content);
  final dynamic list = data is List
      ? data
      : (data is Map ? (data['channels'] ?? data['items'] ?? const []) : const []);
  final out = <Channel>[];
  for (final e in list) {
    if (e is! Map) continue;
    final url = (e['url'] ?? e['stream'] ?? '').toString();
    if (url.isEmpty) continue;
    final h = <String, String>{};
    final rawH = e['headers'];
    if (rawH is Map) {
      rawH.forEach((k, v) => h[k.toString()] = v.toString());
    }
    out.add(Channel(
      name: (e['name'] ?? e['title'] ?? url).toString(),
      url: url,
      group: (e['group'] ?? e['category'] ?? 'Diğer').toString(),
      logo: (e['logo'] ?? e['image'])?.toString(),
      headers: h,
      sourceId: sourceId,
    ));
  }
  return out;
}
