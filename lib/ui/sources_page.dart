import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../services/app_state.dart';

class SourcesPage extends StatelessWidget {
  const SourcesPage({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: const Text('Kaynaklar'),
          actions: [
            IconButton(
              tooltip: 'Yenile',
              icon: const Icon(Icons.refresh),
              onPressed: state.refreshAll,
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          icon: const Icon(Icons.add),
          label: const Text('Kaynak ekle'),
          onPressed: () => _showAddSheet(context),
        ),
        body: ListView(
          children: [
            SwitchListTile(
              title: const Text('Trafik yakalama / APK düzenleme uyarısı'),
              subtitle: const Text(
                  'Yalnızca Android. Algılarsa uyarır; uygulamayı engellemez.'),
              value: state.securityWarn,
              onChanged: state.setSecurityWarn,
            ),
            const Divider(),
            if (state.sources.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('Kaynak yok. Aşağıdaki düğmeyle ekleyin.'),
              ),
            for (final s in state.sources)
              ListTile(
                leading: Icon(s.kind == 'url' ? Icons.link : Icons.description),
                title: Text(s.name),
                subtitle: Text(
                  state.errors[s.id] != null
                      ? 'Hata: ${state.errors[s.id]}'
                      : (s.kind == 'url' ? s.value : 'Yerel içerik'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: state.errors[s.id] != null
                      ? TextStyle(color: Theme.of(context).colorScheme.error)
                      : null,
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => state.removeSource(s),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showAddSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (c) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.link),
              title: const Text('URL ile ekle (M3U / M3U8 / JSON)'),
              onTap: () {
                Navigator.pop(c);
                _addUrl(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.paste),
              title: const Text('Metin yapıştır'),
              onTap: () {
                Navigator.pop(c);
                _addText(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.folder_open),
              title: const Text('Dosyadan ekle (.m3u, .m3u8, .json, .txt)'),
              onTap: () {
                Navigator.pop(c);
                _addFile(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addUrl(BuildContext context) async {
    final name = TextEditingController();
    final url = TextEditingController();
    final ok = await _dialog(context, 'URL ile ekle', [
      TextField(
          controller: name,
          decoration: const InputDecoration(labelText: 'Ad')),
      TextField(
          controller: url,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(labelText: 'URL (https://…)')),
    ]);
    if (ok && url.text.trim().isNotEmpty) {
      await state.addSource(name.text.trim(), 'url', url.text.trim());
    }
  }

  Future<void> _addText(BuildContext context) async {
    final name = TextEditingController();
    final body = TextEditingController();
    final ok = await _dialog(context, 'Metin yapıştır', [
      TextField(
          controller: name,
          decoration: const InputDecoration(labelText: 'Ad')),
      TextField(
          controller: body,
          maxLines: 8,
          decoration: const InputDecoration(
              labelText: 'M3U veya JSON içeriği', alignLabelWithHint: true)),
    ]);
    if (ok && body.text.trim().isNotEmpty) {
      await state.addSource(name.text.trim(), 'text', body.text);
    }
  }

  Future<void> _addFile(BuildContext context) async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['m3u', 'm3u8', 'json', 'txt'],
      withData: true,
    );
    final f = res?.files.single;
    if (f == null || f.bytes == null) return;
    await state.addSource(
        f.name, 'text', utf8.decode(f.bytes!, allowMalformed: true));
  }

  Future<bool> _dialog(
      BuildContext context, String title, List<Widget> fields) async {
    final r = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: fields)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('İptal')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Ekle')),
        ],
      ),
    );
    return r ?? false;
  }
}
