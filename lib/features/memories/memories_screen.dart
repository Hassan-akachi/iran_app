import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'audio_note_player.dart';
import 'video_screen.dart';
import 'add_memory_screen.dart';
import 'audience.dart';
import 'audience_picker.dart';
import '../../l10n/l10n.dart';
import '../../core/data_saver.dart';

/// The memories feed: generation albums on top, filter chips, then an endless list that loads
/// the next page (using the API's cursor) as you scroll near the bottom.
class MemoriesScreen extends ConsumerStatefulWidget {
  const MemoriesScreen({super.key, required this.family});

  final MyFamily family;

  @override
  ConsumerState<MemoriesScreen> createState() => _MemoriesScreenState();
}

/// What the chips filter on: everything, whole-family memories, or one generation.
typedef _Filter = ({String? scope, int? generation});

class _MemoriesScreenState extends ConsumerState<MemoriesScreen> {
  final _scroll = ScrollController();
  final List<Memory> _items = [];
  _Filter _filter = (scope: null, generation: null);
  String? _cursor;
  bool _loading = false;
  bool _done = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 400) _loadMore();
    });
    _reload(refreshAlbums: false);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// refreshAlbums is false on first load: invalidating a provider while the screen is
  /// still being built isn't allowed, and the albums are loading anyway.
  Future<void> _reload({bool refreshAlbums = true}) async {
    setState(() {
      _items.clear();
      _cursor = null;
      _done = false;
      _error = null;
    });
    if (refreshAlbums) ref.invalidate(generationAlbumsProvider(widget.family.id));
    await _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading || _done) return;
    setState(() => _loading = true);
    try {
      final page = await ref.read(apiProvider).memories(
            widget.family.id,
            scope: _filter.scope,
            generation: _filter.generation,
            cursor: _cursor,
          );
      if (!mounted) return;
      setState(() {
        _items.addAll(page.items);
        _cursor = page.nextCursor;
        _done = page.nextCursor == null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _setFilter(_Filter f) {
    if (f == _filter) return;
    _filter = f;
    _reload();
  }

  Future<void> _add() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => AddMemoryScreen(family: widget.family)),
    );
    if (created == true) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final albums = ref.watch(generationAlbumsProvider(widget.family.id));
    final graph = ref.watch(graphProvider(widget.family.id)).valueOrNull;

    return Scaffold(
      floatingActionButton: widget.family.canAddMemories
          ? FloatingActionButton.extended(onPressed: _add, icon: const Icon(Icons.add), label: Text(context.l10n.addMemory))
          : null,
      body: RefreshIndicator(
        onRefresh: _reload,
        child: ListView(
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Text(context.l10n.generations, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            SizedBox(
              height: 96,
              child: albums.when(
                data: (list) => ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, i) => _AlbumCard(
                    album: list[i],
                    selected: _filter.generation == list[i].generation,
                    onTap: () => _setFilter((scope: 'GENERATION', generation: list[i].generation)),
                  ),
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('$e'),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(spacing: 8, children: [
              ChoiceChip(
                label: Text(context.l10n.all),
                selected: _filter.scope == null,
                onSelected: (_) => _setFilter((scope: null, generation: null)),
              ),
              ChoiceChip(
                label: Text(context.l10n.wholeFamily),
                selected: _filter.scope == 'FAMILY',
                onSelected: (_) => _setFilter((scope: 'FAMILY', generation: null)),
              ),
              ChoiceChip(
                label: Text(context.l10n.personal),
                selected: _filter.scope == 'PERSONAL',
                onSelected: (_) => _setFilter((scope: 'PERSONAL', generation: null)),
              ),
            ]),
            const SizedBox(height: 12),
            for (var i = 0; i < _items.length; i++)
              _MemoryCard(
                memory: _items[i],
                graph: graph,
                family: widget.family,
                onUpdated: (m) => setState(() => _items[i] = m),
              ),
            if (_loading) const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  Text(_error!, textAlign: TextAlign.center),
                  TextButton(onPressed: _loadMore, child: Text(context.l10n.tryAgain)),
                ]),
              ),
            if (_done && _items.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32),
                child: Center(child: Text(context.l10n.noMemoriesHere, style: const TextStyle(color: IranColors.muted))),
              ),
          ],
        ),
      ),
    );
  }
}

class _AlbumCard extends StatelessWidget {
  const _AlbumCard({required this.album, required this.selected, required this.onTap});

  final GenerationAlbum album;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? IranColors.indigo : Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          width: 140,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? IranColors.indigo : Theme.of(context).colorScheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(context.l10n.genShort(album.generation),
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800, color: selected ? Colors.white : Theme.of(context).colorScheme.primary)),
              const SizedBox(height: 4),
              Text('${album.people} people · ${album.memories} memories',
                  style: TextStyle(fontSize: 12, color: selected ? Colors.white70 : IranColors.muted)),
            ],
          ),
        ),
      ),
    );
  }
}

class _MemoryCard extends ConsumerWidget {
  const _MemoryCard({required this.memory, required this.graph, required this.family, required this.onUpdated});

  final Memory memory;
  final FamilyGraphData? graph;
  final MyFamily family;
  final ValueChanged<Memory> onUpdated;

  Future<void> _changeAudience(BuildContext context, WidgetRef ref) async {
    if (graph == null) return;
    final updated = await showAudienceSheet(context, ref, family: family, people: graph!.people, memory: memory);
    if (updated != null) onUpdated(updated);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audience = AudienceType.fromApi(memory.audience);
    final audienceLabel = switch (audience) {
      AudienceType.family => context.l10n.audienceFamily,
      AudienceType.nuclear => context.l10n.audienceNuclear,
      AudienceType.extended => context.l10n.audienceExtended,
      AudienceType.people => context.l10n.audiencePeople,
    };
    final badge = switch (memory.scope) {
      'FAMILY' => context.l10n.wholeFamily,
      'GENERATION' => context.l10n.genShort(memory.generation ?? 1),
      _ => context.l10n.personal,
    };
    final people = memory.personIds.map((id) => graph?.byId[id]?.displayName).whereType<String>().toList();
    final meta = [formatDate(memory.memoryDate), memory.place].whereType<String>().join(' · ');
    // Photos and videos show as thumbnails (videos with a play badge); voice notes as players.
    final visuals = memory.media.where((m) => m.kind != 'AUDIO' && m.thumbnailUrl != null).toList();
    final voices = memory.media.where((m) => m.kind == 'AUDIO').toList();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: const Color(0xFFFBEFD9), borderRadius: BorderRadius.circular(8)),
                child: Text(badge,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF6B4510))),
              ),
              // Who can see it: a lock for anything narrower than the whole family.
              if (audience != AudienceType.family) ...[
                const SizedBox(width: 8),
                const Icon(Icons.lock_outline, size: 14, color: IranColors.muted),
                const SizedBox(width: 2),
                Text(audienceLabel, style: const TextStyle(fontSize: 11, color: IranColors.muted)),
              ],
              const Spacer(),
              if (meta.isNotEmpty) Text(meta, style: const TextStyle(fontSize: 12, color: IranColors.muted)),
            ]),
            const SizedBox(height: 10),
            Text(memory.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            if (memory.story != null) ...[
              const SizedBox(height: 6),
              Text(memory.story!, maxLines: 4, overflow: TextOverflow.ellipsis),
            ],
            if (visuals.isNotEmpty) ...[
              const SizedBox(height: 10),
              SizedBox(
                height: 96,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: visuals.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final m = visuals[i];
                    final thumb = ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(DataSaver.image(m.thumbnailUrl!, width: 96), width: 96, height: 96, fit: BoxFit.cover),
                    );
                    if (m.kind != 'VIDEO') return thumb;
                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => VideoScreen(url: m.url, title: memory.title))),
                      child: Stack(alignment: Alignment.center, children: [
                        thumb,
                        const DecoratedBox(
                          decoration: BoxDecoration(color: Colors.black45, shape: BoxShape.circle),
                          child: Padding(
                            padding: EdgeInsets.all(6),
                            child: Icon(Icons.play_arrow, color: Colors.white, size: 28, semanticLabel: 'Play video'),
                          ),
                        ),
                      ]),
                    );
                  },
                ),
              ),
            ],
            for (var i = 0; i < voices.length; i++) ...[
              const SizedBox(height: 10),
              AudioNotePlayer.network(voices[i].url,
                  label: voices.length > 1 ? context.l10n.voiceNoteN(i + 1) : context.l10n.voiceNote),
            ],
            if (people.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final name in people)
                  Chip(label: Text(name, style: const TextStyle(fontSize: 12)), visualDensity: VisualDensity.compact),
              ]),
            ],
            if (memory.createdByName != null || memory.canChangeAudience) ...[
              const SizedBox(height: 8),
              Row(children: [
                if (memory.createdByName != null)
                  Expanded(
                    child: Text(context.l10n.addedBy(memory.createdByName ?? ''),
                        style: const TextStyle(fontSize: 12, color: IranColors.muted)),
                  )
                else
                  const Spacer(),
                if (memory.canChangeAudience)
                  TextButton.icon(
                    onPressed: graph == null ? null : () => _changeAudience(context, ref),
                    icon: const Icon(Icons.lock_person_outlined, size: 18),
                    label: Text(context.l10n.changeWhoCanSee),
                  ),
              ]),
            ],
          ],
        ),
      ),
    );
  }
}
