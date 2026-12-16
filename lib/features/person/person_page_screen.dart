import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../memories/audio_note_player.dart';
import '../memories/video_screen.dart';
import '../tree/person_avatar.dart';
import '../tree/person_details.dart';
import 'life_events.dart';
import '../../l10n/l10n.dart';
import '../../core/data_saver.dart';

/// A person's full page. Wide screens (900 px+): profile on the left, life timeline on the right.
/// Phones: two tabs, Profile and Life.
class PersonPageScreen extends ConsumerWidget {
  const PersonPageScreen({super.key, required this.family, required this.personId});

  final MyFamily family;
  final String personId;

  void _open(BuildContext context, String id) => Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => PersonPageScreen(family: family, personId: id)),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(graphProvider(family.id)).valueOrNull;
    final person = g?.byId[personId];
    if (g == null || person == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    }

    final profile = PersonDetails(
      family: family,
      graph: g,
      person: person,
      showOpenPage: false,
      onSelect: (id) => _open(context, id),
    );
    final timeline = _Timeline(family: family, graph: g, person: person, onOpen: (id) => _open(context, id));
    final wide = MediaQuery.sizeOf(context).width >= 900;

    if (wide) {
      return Scaffold(
        appBar: AppBar(title: Text(person.displayName)),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1240),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 400, child: profile),
              const VerticalDivider(width: 1),
              Expanded(child: timeline),
            ]),
          ),
        ),
      );
    }
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(person.displayName),
          bottom: TabBar(tabs: [Tab(text: context.l10n.tabProfile), Tab(text: context.l10n.tabLife)]),
        ),
        body: TabBarView(children: [profile, timeline]),
      ),
    );
  }
}

class _Timeline extends ConsumerWidget {
  const _Timeline({required this.family, required this.graph, required this.person, required this.onOpen});

  final MyFamily family;
  final FamilyGraphData graph;
  final Person person;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memories = ref.watch(personTimelineMemoriesProvider((familyId: family.id, personId: person.id)));
    final events = buildLifeEvents(graph, person, memories.valueOrNull ?? const [], words: _L10nLifeWords(context.l10n));
    final first = person.preferredName ?? person.firstName;

    final children = <Widget>[
      Text(context.l10n.personsLife(first), style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 4),
      Text(
        memories.isLoading ? '${context.l10n.lifeBuiltFrom} ${context.l10n.loadingMemories}' : context.l10n.lifeBuiltFrom,
        style: const TextStyle(color: IranColors.muted),
      ),
      const SizedBox(height: 20),
    ];

    if (events.isEmpty) {
      children.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Text(context.l10n.lifeEmpty,
            style: const TextStyle(color: IranColors.muted)),
      ));
    }

    int? lastYear;
    var undatedHeader = false;
    for (var i = 0; i < events.length; i++) {
      final e = events[i];
      final year = e.date?.year;
      if (year != null && year != lastYear) {
        children.add(_YearHeader('$year', age: ageAt(person, DateTime(year, 12, 31))));
        lastYear = year;
      } else if (year == null && !undatedHeader) {
        children.add(const _YearHeader('Undated'));
        undatedHeader = true;
      }
      children.add(_EventTile(
        event: e,
        person: person,
        graph: graph,
        last: i == events.length - 1,
        onOpen: onOpen,
      ));
    }

    if ((memories.valueOrNull?.length ?? 0) >= 50) {
      children.add(Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Text(context.l10n.recent50,
            style: const TextStyle(color: IranColors.muted, fontSize: 12)),
      ));
    }

    return ListView(padding: const EdgeInsets.fromLTRB(24, 20, 24, 40), children: children);
  }
}

class _YearHeader extends StatelessWidget {
  const _YearHeader(this.text, {this.age});

  final String text;
  final int? age;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 6),
        child: Row(children: [
          Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          if (age != null) ...[
            const SizedBox(width: 8),
            Text('age $age', style: const TextStyle(color: IranColors.muted)),
          ],
        ]),
      );
}

class _EventTile extends StatelessWidget {
  const _EventTile({
    required this.event,
    required this.person,
    required this.graph,
    required this.last,
    required this.onOpen,
  });

  final LifeEvent event;
  final Person person;
  final FamilyGraphData graph;
  final bool last;
  final ValueChanged<String> onOpen;

  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  (IconData, Color) get _style => switch (event.kind) {
        LifeEventKind.born => (Icons.child_friendly_outlined, const Color(0xFF3E8E5E)),
        LifeEventKind.married => (Icons.favorite_border, IranColors.ochre),
        LifeEventKind.divorced => (Icons.heart_broken_outlined, IranColors.muted),
        LifeEventKind.adopted => (Icons.family_restroom, const Color(0xFF5B6BB5)),
        LifeEventKind.childBorn => (Icons.cake_outlined, const Color(0xFF3E8E5E)),
        LifeEventKind.grandchildBorn => (Icons.cake_outlined, const Color(0xFF6BAA84)),
        LifeEventKind.loss => (Icons.local_florist_outlined, IranColors.muted),
        LifeEventKind.memory => (Icons.photo_library_outlined, const Color(0xFF3E5BA9)),
        LifeEventKind.died => (Icons.local_florist, IranColors.muted),
      };

  @override
  Widget build(BuildContext context) {
    final (icon, colour) = _style;
    final d = event.date;
    final dateText = d == null ? null : '${d.day} ${_months[d.month - 1]}';
    final other = event.otherPersonId == null ? null : graph.byId[event.otherPersonId];
    final m = event.memory;

    // A rail on the left (dot + line) ties the entries into one story. The line is a positioned
    // child, so it stretches to the entry's height without IntrinsicHeight (which some children,
    // like the audio slider, can't size for).
    return Stack(children: [
      if (!last)
        PositionedDirectional(
          start: 17,
          top: 32,
          bottom: 0,
          child: Container(width: 2, color: Theme.of(context).colorScheme.outlineVariant),
        ),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: 36,
          child: Container(
            width: 32,
            height: 32,
            margin: const EdgeInsets.only(right: 4),
            decoration: BoxDecoration(color: colour.withValues(alpha: 0.15), shape: BoxShape.circle),
            child: Icon(icon, size: 18, color: colour),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 18, top: 4),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Text(event.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                ),
                if (dateText != null) Text(dateText, style: const TextStyle(color: IranColors.muted, fontSize: 12)),
              ]),
              if (event.detail != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(event.detail!, style: const TextStyle(color: IranColors.muted)),
                ),
              if (other != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: ActionChip(
                    avatar: PersonAvatar(person: other, radius: 10),
                    label: Text(other.displayName),
                    onPressed: () => onOpen(other.id),
                  ),
                ),
              if (m != null) _MemoryBody(memory: m),
            ]),
          ),
        ),
      ]),
    ]);
  }
}

class _MemoryBody extends StatelessWidget {
  const _MemoryBody({required this.memory});

  final Memory memory;

  @override
  Widget build(BuildContext context) {
    final visuals = memory.media.where((x) => x.kind != 'AUDIO' && x.thumbnailUrl != null).toList();
    final voices = memory.media.where((x) => x.kind == 'AUDIO').toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (memory.story != null)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(memory.story!, maxLines: 6, overflow: TextOverflow.ellipsis, style: const TextStyle(height: 1.45)),
        ),
      if (visuals.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Wrap(spacing: 8, runSpacing: 8, children: [
            for (final v in visuals)
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: v.kind == 'VIDEO'
                    ? () => Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => VideoScreen(url: v.url, title: memory.title)))
                    : null,
                child: Stack(alignment: Alignment.center, children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(DataSaver.image(v.thumbnailUrl!, width: 120), width: 120, height: 120, fit: BoxFit.cover),
                  ),
                  if (v.kind == 'VIDEO')
                    const DecoratedBox(
                      decoration: BoxDecoration(color: Colors.black45, shape: BoxShape.circle),
                      child: Padding(padding: EdgeInsets.all(6), child: Icon(Icons.play_arrow, color: Colors.white)),
                    ),
                ]),
              ),
          ]),
        ),
      for (final v in voices)
        Padding(padding: const EdgeInsets.only(top: 8), child: AudioNotePlayer.network(v.url, label: context.l10n.voiceNote)),
      if (memory.createdByName != null)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(context.l10n.sharedBy(memory.createdByName ?? ''), style: const TextStyle(color: IranColors.muted, fontSize: 12)),
        ),
    ]);
  }
}

/// The timeline's sentences in the app's language.
class _L10nLifeWords extends LifeWords {
  const _L10nLifeWords(this.l);
  final AppLocalizations l;

  @override
  String born(String name) => l.lifeBorn(name);
  @override
  String married(String name) => l.lifeMarried(name);
  @override
  String childBorn(String gender, String name) => l.lifeChildBorn(gender, name);
  @override
  String grandchildBorn(String gender, String name) => l.lifeGrandchildBorn(gender, name);
  @override
  String divorced(String reason, String name) => l.lifeDivorced(reason, name);
  @override
  String adopted(String kind, String name) => l.lifeAdopted(kind, name);
  @override
  String lost(String rel, String gender, String name) => switch (rel) {
        'parent' => l.lifeLostParent(gender, name),
        'spouse' => l.lifeLostSpouse(gender, name),
        'formerSpouse' => l.lifeLostFormerSpouse(gender, name),
        _ => l.lifeLostChild(gender, name),
      };
  @override
  String died(String name) => l.lifeDied(name);
}
