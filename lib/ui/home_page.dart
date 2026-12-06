import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../services/security_check.dart';
import 'player_page.dart';
import 'sources_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.state});
  final AppState state;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String query = '';
  String? group;
  bool favOnly = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _securityCheck());
  }

  Future<void> _securityCheck() async {
    if (!widget.state.securityWarn) return;
    final found = await SecurityCheck.scan();
    if (found.isEmpty || !mounted) return;
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Uyarı'),
        content: Text(
            'Cihazda trafik yakalama / APK düzenleme araçları algılandı:\n\n'
            '${found.join('\n')}\n\nUygulama çalışmaya devam eder.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c), child: const Text('Tamam'))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final q = query.toLowerCase();
        final list = s.channels.where((c) {
          if (favOnly && !s.isFavorite(c)) return false;
          if (group != null && c.group != group) return false;
          if (q.isNotEmpty && !c.name.toLowerCase().contains(q)) return false;
          return true;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('OpenStream'),
            actions: [
              IconButton(
                tooltip: 'Favoriler',
                icon: Icon(favOnly ? Icons.star : Icons.star_border),
                onPressed: () => setState(() => favOnly = !favOnly),
              ),
              IconButton(
                tooltip: 'Kaynaklar',
                icon: const Icon(Icons.playlist_add),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SourcesPage(state: s)),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Ara',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) => setState(() => query = v),
                ),
              ),
              if (s.groups.isNotEmpty)
                SizedBox(
                  height: 48,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: const Text('Tümü'),
                          selected: group == null,
                          onSelected: (_) => setState(() => group = null),
                        ),
                      ),
                      for (final g in s.groups)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(g),
                            selected: group == g,
                            onSelected: (_) => setState(() => group = g),
                          ),
                        ),
                    ],
                  ),
                ),
              if (s.loading) const LinearProgressIndicator(),
              Expanded(
                child: list.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            s.sources.isEmpty
                                ? 'Henüz kaynak yok. Sağ üstteki simgeden M3U/M3U8 veya JSON kaynağı ekleyin.'
                                : 'Kanal bulunamadı.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          final ch = list[i];
                          return ListTile(
                            leading: _Logo(ch.logo),
                            title: Text(ch.name),
                            subtitle: Text(ch.group),
                            trailing: IconButton(
                              icon: Icon(s.isFavorite(ch)
                                  ? Icons.star
                                  : Icons.star_border),
                              onPressed: () => s.toggleFavorite(ch),
                            ),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => PlayerPage(channel: ch)),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo(this.url);
  final String? url;

  @override
  Widget build(BuildContext context) {
    const fallback = Icon(Icons.tv, size: 32);
    if (url == null || url!.isEmpty) {
      return const SizedBox(width: 40, child: fallback);
    }
    return SizedBox(
      width: 40,
      height: 40,
      child: Image.network(
        url!,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => fallback,
      ),
    );
  }
}
