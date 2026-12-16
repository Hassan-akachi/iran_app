import 'dart:math' as math;
import '../tree/scope_picker.dart' show PeoplePicker;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../data/iran_api.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../map/arcs.dart' show generationColour;
import '../person/life_events.dart';
import '../tree/print_tree.dart' show treeFigure, treeBackgroundImage;
import '../tree/tree_style.dart' show familyShortName;
import 'book_plan.dart';

// ============================================================================================
// Entry point: options sheet → loading screen → preview (Print, Share, Save as PDF)
// ============================================================================================

/// Opens the family book: pick options, then the book is put together on the phone.
Future<void> showFamilyBook(BuildContext context, MyFamily family) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final me = container.read(authProvider).valueOrNull;
  // The sheet needs the tree to offer "Whose household?", branches and generations.
  FamilyGraphData? graph;
  try {
    graph = await container.read(graphProvider(family.id).future);
  } catch (_) {
    graph = null; // the sheet still offers "Entire family"
  }
  if (!context.mounted) return;
  final options = await showModalBottomSheet<BookOptions>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _BookSheet(compiledBy: me?.displayName, graph: graph, myPersonId: family.myPersonId),
  );
  if (options == null || !context.mounted) return;
  await Navigator.of(context).push(MaterialPageRoute(builder: (_) => FamilyBookScreen(family: family, options: options)));
}

class FamilyBookScreen extends ConsumerStatefulWidget {
  const FamilyBookScreen({super.key, required this.family, required this.options});

  final MyFamily family;
  final BookOptions options;

  @override
  ConsumerState<FamilyBookScreen> createState() => _FamilyBookScreenState();
}

class _FamilyBookScreenState extends ConsumerState<FamilyBookScreen> {
  String _step = 'Gathering the family tree…';
  Uint8List? _pdf;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _make();
  }

  void _say(String s) {
    if (mounted) setState(() => _step = s);
  }

  Future<void> _make() async {
    try {
      final data = await loadBookData(ref.read(apiProvider), widget.family, widget.options, onStep: _say);
      _say('Laying out ${data.plan.chapters.length} chapters…');
      await Future<void>.delayed(const Duration(milliseconds: 50)); // let the message paint
      final bytes = await buildFamilyBook(data);
      if (mounted) setState(() => _pdf = bytes);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.family.name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    return Scaffold(
      appBar: AppBar(title: const Text('Family book')),
      body: _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.error_outline, size: 40),
                  const SizedBox(height: 12),
                  Text('Couldn’t make the book: $_error', textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {
                      setState(() => _error = null);
                      _make();
                    },
                    child: const Text('Try again'),
                  ),
                ]),
              ),
            )
          : _pdf == null
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text(_step),
                  ]),
                )
              : PdfPreview(
                  build: (_) async => _pdf!,
                  pdfFileName: '$name-family-book.pdf',
                  canChangePageFormat: false,
                  canChangeOrientation: false,
                  canDebug: false,
                ),
    );
  }
}

class _BookSheet extends StatefulWidget {
  const _BookSheet({this.compiledBy, this.graph, this.myPersonId});
  final String? compiledBy;
  final FamilyGraphData? graph;
  final String? myPersonId;

  @override
  State<_BookSheet> createState() => _BookSheetState();
}

class _BookSheetState extends State<_BookSheet> {
  BookAudience _audience = BookAudience.family;
  late String? _anchor = widget.myPersonId;
  final Set<String> _people = {};
  final Set<int> _generations = {};
  String? _branch;
  BookScope _scope = BookScope.ancestors;

  /// Why "Make the book" can't go ahead yet, or null.
  String? get _problem => switch (_audience) {
        BookAudience.nuclear || BookAudience.extended when _anchor == null => 'Choose whose household the book is for.',
        BookAudience.people when _people.isEmpty => 'Choose at least one person the book is for.',
        BookAudience.connection when _people.length < 2 => 'Choose at least two people to connect.',
        BookAudience.custom when _people.isEmpty && _generations.isEmpty && _branch == null =>
          'Choose a generation, a branch or some people.',
        _ => null,
      };

  Widget _audienceSection(BuildContext context) {
    final g = widget.graph;
    final people = g?.people ?? const <Person>[];
    final muted = Theme.of(context).textTheme.bodySmall;
    // Searchable, so it still works for a family of hundreds.
    Widget peopleChips() => PeoplePicker(
          people: [...people]..sort((a, b) => a.displayName.compareTo(b.displayName)),
          selected: _people,
          onChanged: (ids) => setState(() => _people
            ..clear()
            ..addAll(ids)),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Who is this book for?', style: TextStyle(fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      Wrap(spacing: 6, runSpacing: 6, children: [
        for (final a in BookAudience.values)
          if (a == BookAudience.family || g != null)
            ChoiceChip(
              label: Text(a.label),
              selected: _audience == a,
              onSelected: (_) => setState(() {
                _audience = a;
                // A household or a custom book is usually about living people too.
                if (a != BookAudience.family && a != BookAudience.people) _scope = BookScope.everyone;
              }),
            ),
      ]),
      const SizedBox(height: 6),
      Text(_audience.explain, style: muted),
      if (_audience.hasAnchor) ...[
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _anchor,
          decoration: const InputDecoration(labelText: 'Whose household?'),
          items: [
            for (final p in people)
              DropdownMenuItem(value: p.id, child: Text(p.id == widget.myPersonId ? 'Me (${p.displayName})' : p.displayName)),
          ],
          onChanged: (v) => setState(() => _anchor = v),
        ),
      ],
      if (_audience == BookAudience.people || _audience == BookAudience.connection) ...[
        const SizedBox(height: 8),
        peopleChips(),
      ],
      if (_audience == BookAudience.custom && g != null) ...[
        const SizedBox(height: 8),
        Text('Generations', style: muted),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (var n = 1; n <= g.generations; n++)
            FilterChip(
              label: Text('${ordinal(n)} generation'),
              selected: _generations.contains(n),
              onSelected: (on) => setState(() => on ? _generations.add(n) : _generations.remove(n)),
            ),
        ]),
        const SizedBox(height: 8),
        DropdownButtonFormField<String?>(
          initialValue: _branch,
          decoration: const InputDecoration(labelText: 'A branch: someone and all their descendants'),
          items: [
            const DropdownMenuItem<String?>(value: null, child: Text('No branch')),
            for (final p in people) DropdownMenuItem<String?>(value: p.id, child: Text(p.displayName)),
          ],
          onChanged: (v) => setState(() => _branch = v),
        ),
        const SizedBox(height: 8),
        Text('People', style: muted),
        peopleChips(),
      ],
      const SizedBox(height: 6),
      Text('Private memories go in only if everyone the book is for may already see them. '
          'Phone numbers, addresses and health records are never in the book.', style: muted),
      const SizedBox(height: 12),
    ]);
  }
  bool _a5 = false;
  bool _photos = true;
  bool _hideLiving = true;
  final _dedication = TextEditingController();
  late final _compiledBy = TextEditingController(text: widget.compiledBy ?? '');

  @override
  void dispose() {
    _dedication.dispose();
    _compiledBy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String? clean(String s) => s.trim().isEmpty ? null : s.trim();
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.9),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text('Family book', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              const Text('A printable book of your family: the story, the tree, a chapter for each person '
                  'with their life and memories, and where the family has lived.',
                  style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 16),
              _audienceSection(context),
              const Text('Chapters for', style: TextStyle(fontWeight: FontWeight.w600)),
              RadioGroup<BookScope>(
                groupValue: _scope,
                onChanged: (v) => setState(() => _scope = v ?? _scope),
                child: Column(children: [
                  for (final s in BookScope.values)
                    RadioListTile<BookScope>(
                      contentPadding: EdgeInsets.zero,
                      value: s,
                      title: Text(s.label),
                      subtitle: Text(s.explain),
                    ),
                ]),
              ),
              const SizedBox(height: 4),
              const Text('Size', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: false, label: Text('A4')),
                  ButtonSegment(value: true, label: Text('A5 booklet')),
                ],
                selected: {_a5},
                onSelectionChanged: (s) => setState(() => _a5 = s.first),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Include photos'),
                subtitle: const Text('Profile photos and photos from memories (a bigger file)'),
                value: _photos,
                onChanged: (v) => setState(() => _photos = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Hide dates of living relatives'),
                subtitle: const Text('Leaves out their birth dates and timelines; a book gets passed around'),
                value: _hideLiving,
                onChanged: (v) => setState(() => _hideLiving = v),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _dedication,
                maxLines: 3,
                maxLength: 400,
                decoration: const InputDecoration(
                  labelText: 'Dedication (optional)',
                  hintText: 'e.g. For Mama, who remembered everyone’s birthday',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _compiledBy,
                maxLength: 80,
                decoration: const InputDecoration(labelText: 'Compiled by', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: () {
                  final problem = _problem;
                  if (problem != null) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(problem)));
                    return;
                  }
                  Navigator.of(context).pop(BookOptions(
                    audience: _audience,
                    anchorPersonId: _anchor,
                    chosenPeople: {..._people},
                    chosenGenerations: {..._generations},
                    branchOf: _branch,
                    scope: _scope,
                    a5: _a5,
                    includePhotos: _photos,
                    hideLivingDates: _hideLiving,
                    dedication: clean(_dedication.text),
                    compiledBy: clean(_compiledBy.text),
                  ));
                },
                icon: const Icon(Icons.menu_book_outlined),
                label: const Text('Make the book'),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              ),
              const SizedBox(height: 6),
              const Text('It’s put together on your phone. From the preview you can print, share, or save as PDF.',
                  textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 12)),
            ]),
          ),
        ),
      ),
    );
  }
}

// ============================================================================================
// Data: everything is fetched first, so drawing is fast and can't half-fail
// ============================================================================================

class BookData {
  BookData({
    required this.family,
    required this.graph,
    required this.plan,
    required this.options,
    required this.map,
    required this.images,
    required this.fonts,
    this.treeBackground,
  });

  /// The illustrated tree behind the family-tree page (null if it couldn't be read).
  final pw.ImageProvider? treeBackground;

  final MyFamily family;
  final FamilyGraphData graph;
  final BookPlan plan;
  final BookOptions options;
  final FamilyMap? map;

  /// Downloaded pictures by URL (missing ones are simply left out).
  final Map<String, pw.ImageProvider> images;
  final _Fonts fonts;
}

/// Most memories read for one book (6 pages of 50).
const _memoryLimit = 300;

/// Most pictures in one book, to keep the file a sensible size to share on WhatsApp.
const _imageLimit = 80;

Future<BookData> loadBookData(IranApi api, MyFamily family, BookOptions options,
    {required void Function(String) onStep}) async {
  final fullGraph = await api.graph(family.id);

  // A household book: ask the server who the household is (the same rule it enforces).
  var group = <String>{};
  if (options.audience.hasAnchor) {
    final preview = await api.audiencePreview(family.id, options.audience.api, anchorPersonId: options.anchorPersonId);
    group = {for (final m in preview.members) m.personId};
  }
  final readers = bookReaders(options, group: group);
  final only = bookPeople(fullGraph, options, group: group);
  final graph = only == null ? fullGraph : onlyPeople(fullGraph, only);

  onStep('Collecting memories…');
  final memories = <Memory>[];
  String? cursor;
  do {
    final page = await api.memories(family.id, cursor: cursor, size: 50);
    memories.addAll(page.items);
    cursor = page.nextCursor;
  } while (cursor != null && memories.length < _memoryLimit);

  // Keep only memories every reader may see. Household memories need their household's
  // members: one request per household used (usually only a few).
  final groups = <String, Set<String>>{};
  if (readers != null) {
    for (final m in memories) {
      if ((m.audience != 'NUCLEAR' && m.audience != 'EXTENDED') || m.audienceAnchorId == null) continue;
      final key = groupKey(m.audience, m.audienceAnchorId);
      if (groups.containsKey(key)) continue;
      try {
        final p = await api.audiencePreview(family.id, m.audience, anchorPersonId: m.audienceAnchorId);
        groups[key] = {for (final x in p.members) x.personId};
      } catch (_) {
        groups[key] = const {}; // unknown household: leave its memories out
      }
    }
  }
  memories.retainWhere((m) => memoryFitsReaders(m, readers, groups));

  // The map page covers the whole family's journeys, so a book about part of the family
  // leaves it out rather than show other people's moves.
  FamilyMap? map;
  if (only == null) {
    onStep('Finding where everyone has lived…');
    try {
      map = await api.familyMap(family.id);
    } catch (_) {
      map = null; // the book still works without the map page
    }
  }

  final plan = BookPlan.build(graph, memories, options);

  final urls = <String>[
    if (family.logoUrl != null) family.logoUrl!,
    if (options.includePhotos) ...[
      for (final c in plan.chapters)
        if (c.person.profilePhotoUrl != null) c.person.profilePhotoUrl!,
      for (final m in [...plan.familyMemories, for (final c in plan.chapters) ...c.memories.take(BookPlan.memoriesPerChapter)])
        for (final x in m.media.where((x) => x.kind == 'PHOTO').take(2)) x.thumbnailUrl ?? x.url,
    ],
  ].toSet().take(_imageLimit).toList();

  final images = <String, pw.ImageProvider>{};
  for (var i = 0; i < urls.length; i += 6) {
    onStep('Downloading photos (${math.min(i + 6, urls.length)} of ${urls.length})…');
    await Future.wait(urls.skip(i).take(6).map((u) async {
      try {
        images[u] = await networkImage(u).timeout(const Duration(seconds: 20));
      } catch (_) {
        // a missing picture shouldn't stop the book
      }
    }));
  }

  onStep('Loading fonts…');
  final fonts = await _Fonts.load();
  final treeBackground = await treeBackgroundImage();
  return BookData(
    family: family,
    graph: graph,
    plan: plan,
    options: options,
    map: (map == null || map.places.isEmpty) ? null : map,
    images: images,
    fonts: fonts,
    treeBackground: treeBackground,
  );
}

class _Fonts {
  _Fonts(this.theme, this.sans, this.sansBold);
  final pw.ThemeData theme;
  final pw.Font? sans;
  final pw.Font? sansBold;

  /// Noto Serif for reading, Noto Sans for labels. Both have Yorùbá, Igbo and Hausa letters
  /// (ẹ ọ ṣ ị ụ ƙ ɗ and tone marks), which the built-in PDF fonts don't.
  static Future<_Fonts> load() async {
    try {
      final theme = pw.ThemeData.withFont(
        base: await PdfGoogleFonts.notoSerifRegular(),
        bold: await PdfGoogleFonts.notoSerifBold(),
        italic: await PdfGoogleFonts.notoSerifItalic(),
        boldItalic: await PdfGoogleFonts.notoSerifBoldItalic(),
      );
      return _Fonts(theme, await PdfGoogleFonts.notoSansRegular(), await PdfGoogleFonts.notoSansBold());
    } catch (_) {
      return _Fonts(pw.ThemeData(), null, null); // offline: built-in fonts
    }
  }
}

// ============================================================================================
// Drawing
// ============================================================================================

final _indigo = PdfColor.fromInt(0xFF1E2A5A);
final _ochre = PdfColor.fromInt(0xFFE0A63A);
final _ochreText = PdfColor.fromInt(0xFFA8741A);
final _ink = PdfColor.fromInt(0xFF2A2D35);
final _muted = PdfColor.fromInt(0xFF737A88);
final _rule = PdfColor.fromInt(0xFFD9D4C7);
final _paper = PdfColor.fromInt(0xFFFBF8F2);

const _monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

String _longDate(DateTime d) => '${d.day} ${_monthNames[d.month - 1]} ${d.year}';

/// Builds the book. Page numbers in the contents need to know where chapters land, which is only
/// known after layout, so the book is laid out twice (as LaTeX does): the first pass records the
/// page each section starts on, the second prints the contents with those numbers.
Future<Uint8List> buildFamilyBook(BookData data) async {
  final first = <String, int>{};
  await _compose(data, const {}, first).save();
  final pages = Map<String, int>.of(first);
  return _compose(data, pages, <String, int>{}).save();
}

pw.Document _compose(BookData d, Map<String, int> pages, Map<String, int> record) {
  final o = d.options;
  final format = o.a5 ? PdfPageFormat.a5 : PdfPageFormat.a4;
  final margin = o.a5 ? 40.0 : 56.0;
  final base = o.a5 ? 9.5 : 11.0;
  final st = _Styles(base, d.fonts);
  final doc = pw.Document(
    title: 'The ${familyShortName(d.family.name)} family',
    author: o.compiledBy ?? 'Ìran',
    creator: 'Ìran',
    theme: d.fonts.theme,
  );

  // Marks where a section starts (invisible), for the contents page.
  pw.Widget mark(String id) => pw.Builder(builder: (ctx) {
        record[id] = ctx.pageNumber;
        return pw.SizedBox();
      });

  pw.Widget footer(pw.Context ctx) => pw.Container(
        alignment: pw.Alignment.center,
        margin: const pw.EdgeInsets.only(top: 12),
        child: pw.Text('${ctx.pageNumber}', style: st.small),
      );

  pw.PageTheme theme({bool landscape = false}) => pw.PageTheme(
        pageFormat: landscape ? format.landscape : format,
        margin: pw.EdgeInsets.all(margin),
        buildBackground: (_) => pw.FullPage(ignoreMargins: true, child: pw.Container(color: _paper)),
      );

  final contentWidth = format.width - 2 * margin;

  // ---- cover ----
  doc.addPage(pw.Page(
    pageFormat: format,
    margin: pw.EdgeInsets.zero,
    build: (_) => _cover(d, st, format),
  ));

  // ---- dedication ----
  if (o.dedication != null) {
    doc.addPage(pw.Page(
      pageTheme: theme(),
      build: (_) => pw.Center(
        child: pw.Padding(
          padding: pw.EdgeInsets.symmetric(horizontal: contentWidth * 0.12),
          child: pw.Column(mainAxisSize: pw.MainAxisSize.min, children: [
            _ornament(),
            pw.SizedBox(height: 18),
            pw.Text(o.dedication!, textAlign: pw.TextAlign.center, style: st.body.copyWith(fontSize: base * 1.3, fontStyle: pw.FontStyle.italic, lineSpacing: 4)),
            pw.SizedBox(height: 18),
            _ornament(),
          ]),
        ),
      ),
    ));
  }

  // ---- contents ----
  final entries = <(String id, String title, int level)>[
    ('story', 'Our story', 0),
    ('tree', 'The family tree', 0),
    for (final part in d.plan.parts) ...[
      ('part-${part.generation}', part.title, 0),
      for (final c in part.chapters) ('p-${c.person.id}', c.person.displayName, 1),
    ],
    if (d.map != null) ('map', 'Where we come from', 0),
    if (d.plan.remembered.isNotEmpty) ('memory', 'In loving memory', 0),
    ('notes', 'Notes', 0),
  ];
  doc.addPage(pw.MultiPage(
    pageTheme: theme(),
    footer: footer,
    build: (_) => [
      pw.Text('Contents', style: st.h1),
      pw.SizedBox(height: 16),
      for (final (id, title, level) in entries)
        pw.Padding(
          padding: pw.EdgeInsets.only(left: level * 16.0, top: level == 0 ? 7 : 2, bottom: 2),
          child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
            pw.Text(title, style: level == 0 ? st.bodyBold : st.body),
            pw.SizedBox(width: 6),
            pw.Expanded(
              child: pw.Container(
                height: 1,
                margin: const pw.EdgeInsets.only(bottom: 3),
                decoration: pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: _rule, width: 0.6, style: pw.BorderStyle.dotted))),
              ),
            ),
            pw.SizedBox(width: 6),
            pw.Text(pages[id]?.toString() ?? '', style: st.body),
          ]),
        ),
    ],
  ));

  // ---- our story ----
  doc.addPage(pw.MultiPage(
    pageTheme: theme(),
    footer: footer,
    build: (_) => [
      mark('story'),
      st.kicker('The ${familyShortName(d.family.name)} family'),
      pw.Text('Our story', style: st.h1),
      pw.SizedBox(height: 12),
      ..._paragraphs(d.family.description ?? _storyFallback(d)).map((t) => st.para(t)),
      pw.SizedBox(height: 14),
      _atAGlance(d, st, contentWidth),
      if (d.plan.familyMemories.isNotEmpty) ...[
        pw.SizedBox(height: 20),
        pw.Text('Family memories', style: st.h2),
        pw.SizedBox(height: 6),
        for (final m in d.plan.familyMemories) ..._memory(m, d, st, contentWidth),
      ],
    ],
  ));

  // ---- the tree (landscape if it is wide) ----
  final layoutLandscape = d.graph.people.length > 6;
  final treeFormat = layoutLandscape ? format.landscape : format;
  doc.addPage(pw.Page(
    pageTheme: theme(landscape: layoutLandscape),
    build: (ctx) {
      final w = treeFormat.width - 2 * margin, h = treeFormat.height - 2 * margin - 60;
      return pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        mark('tree'),
        pw.Text('The family tree', style: st.h1),
        pw.Text('${d.graph.people.length} people across ${d.graph.generations} generations', style: st.small),
        pw.SizedBox(height: 12),
        pw.Expanded(
          child: pw.Center(
            child: treeFigure(
              family: d.family,
              graph: d.graph,
              width: w,
              height: h,
              hideLivingDates: o.hideLivingDates,
              background: d.treeBackground,
            ),
          ),
        ),
        pw.Align(alignment: pw.Alignment.center, child: pw.Text('${ctx.pageNumber}', style: st.small)),
      ]);
    },
  ));

  // ---- one part per generation, one chapter per person ----
  for (final part in d.plan.parts) {
    doc.addPage(pw.Page(
      pageTheme: theme(),
      build: (_) => pw.Center(
        child: pw.Column(mainAxisSize: pw.MainAxisSize.min, children: [
          mark('part-${part.generation}'),
          pw.Text('PART ${part.generation}', style: st.kickerStyle),
          pw.SizedBox(height: 10),
          pw.Text('The ${part.title.toLowerCase()}', style: st.display.copyWith(fontSize: base * 2.6, color: _indigo)),
          pw.SizedBox(height: 14),
          _ornament(),
          pw.SizedBox(height: 14),
          for (final c in part.chapters.take(24)) pw.Text(c.person.displayName, style: st.body.copyWith(color: _muted)),
          if (part.chapters.length > 24) pw.Text('and ${part.chapters.length - 24} more', style: st.small),
        ]),
      ),
    ));
    for (final c in part.chapters) {
      doc.addPage(pw.MultiPage(
        pageTheme: theme(),
        footer: (ctx) => pw.Container(
          margin: const pw.EdgeInsets.only(top: 12),
          child: pw.Row(children: [
            pw.Expanded(child: pw.Text(c.person.displayName, style: st.small)),
            pw.Text('${ctx.pageNumber}', style: st.small),
          ]),
        ),
        build: (_) => [mark('p-${c.person.id}'), ..._chapter(c, part, d, st, contentWidth)],
      ));
    }
  }

  // ---- map ----
  if (d.map != null) {
    doc.addPage(pw.MultiPage(
      pageTheme: theme(),
      footer: footer,
      build: (_) => [mark('map'), ..._mapPage(d.map!, st, contentWidth, o.a5)],
    ));
  }

  // ---- in loving memory ----
  if (d.plan.remembered.isNotEmpty) {
    doc.addPage(pw.MultiPage(
      pageTheme: theme(),
      footer: footer,
      build: (_) => [
        mark('memory'),
        pw.Center(child: pw.Text('In loving memory', style: st.h1)),
        pw.SizedBox(height: 8),
        pw.Center(child: _ornament()),
        pw.SizedBox(height: 18),
        for (final p in d.plan.remembered)
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 3),
            child: pw.Center(
              child: pw.RichText(
                textAlign: pw.TextAlign.center,
                text: pw.TextSpan(children: [
                  pw.TextSpan(text: p.displayName, style: st.bodyBold),
                  if (p.years.isNotEmpty && p.years != 'Deceased') pw.TextSpan(text: '   ${p.years}', style: st.body.copyWith(color: _muted)),
                ]),
              ),
            ),
          ),
        pw.SizedBox(height: 18),
        pw.Center(child: pw.Text('Sùn re o. Rest well.', style: st.body.copyWith(fontStyle: pw.FontStyle.italic, color: _muted))),
      ],
    ));
  }

  // ---- notes (for handwriting) ----
  doc.addPage(pw.Page(
    pageTheme: theme(),
    build: (ctx) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
      mark('notes'),
      pw.Text('Notes', style: st.h1),
      pw.Text('What does this book leave out? Write it here, then add it in Ìran so the next edition has it.', style: st.small),
      pw.SizedBox(height: 10),
      for (var i = 0; i < ((format.height - 2 * margin - 110) / 26).floor(); i++)
        pw.Container(width: contentWidth, height: 26, decoration: pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: _rule, width: 0.6)))),
      pw.Spacer(),
      pw.SizedBox(height: 10),
      pw.Center(child: pw.Text('Made with Ìran · ${_longDate(DateTime.now())}', style: st.small)),
    ]),
  ));

  return doc;
}

class _Styles {
  _Styles(this.base, _Fonts f)
      : body = pw.TextStyle(fontSize: base, color: _ink, lineSpacing: base * 0.35),
        bodyBold = pw.TextStyle(fontSize: base, color: _ink, fontWeight: pw.FontWeight.bold),
        small = pw.TextStyle(fontSize: base * 0.78, color: _muted, font: f.sans),
        label = pw.TextStyle(fontSize: base * 0.78, color: _muted, font: f.sans),
        h1 = pw.TextStyle(fontSize: base * 2.1, color: _indigo, fontWeight: pw.FontWeight.bold),
        h2 = pw.TextStyle(fontSize: base * 1.3, color: _indigo, fontWeight: pw.FontWeight.bold),
        display = pw.TextStyle(fontSize: base * 3, fontWeight: pw.FontWeight.bold),
        kickerStyle = pw.TextStyle(fontSize: base * 0.75, color: _ochreText, letterSpacing: 2, font: f.sansBold, fontWeight: pw.FontWeight.bold);

  final double base;
  final pw.TextStyle body, bodyBold, small, label, h1, h2, display, kickerStyle;

  pw.Widget kicker(String s) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 4),
        child: pw.Text(s.toUpperCase(), style: kickerStyle),
      );

  pw.Widget para(String s) => pw.Padding(
        padding: pw.EdgeInsets.only(bottom: base * 0.7),
        child: pw.Text(s, style: body, textAlign: pw.TextAlign.justify),
      );
}

pw.Widget _ornament() => pw.Row(mainAxisSize: pw.MainAxisSize.min, children: [
      pw.Container(width: 28, height: 0.8, color: _ochre),
      pw.SizedBox(width: 6),
      pw.Transform.rotate(angle: math.pi / 4, child: pw.Container(width: 5, height: 5, color: _ochre)),
      pw.SizedBox(width: 6),
      pw.Container(width: 28, height: 0.8, color: _ochre),
    ]);

pw.Widget _cover(BookData d, _Styles st, PdfPageFormat f) {
  final logo = d.family.logoUrl == null ? null : d.images[d.family.logoUrl];
  final s = d.plan.stats;
  final now = DateTime.now();
  final white = PdfColors.white;
  return pw.Container(
    color: _indigo,
    padding: pw.EdgeInsets.symmetric(horizontal: f.width * 0.1, vertical: f.height * 0.08),
    child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
      pw.Text('ÌRAN  ·  A FAMILY BOOK', style: st.kickerStyle.copyWith(color: _ochre)),
      pw.Spacer(flex: 2),
      if (logo != null) ...[
        pw.Container(
          width: st.base * 7,
          height: st.base * 7,
          decoration: pw.BoxDecoration(
            shape: pw.BoxShape.circle,
            color: white,
            border: pw.Border.all(color: _ochre, width: 2),
            image: pw.DecorationImage(image: logo, fit: pw.BoxFit.cover),
          ),
        ),
        pw.SizedBox(height: st.base * 2),
      ],
      pw.Text('The ${d.family.name}', style: st.display.copyWith(color: white, fontSize: st.base * 4)),
      pw.Text('family', style: st.display.copyWith(color: white, fontSize: st.base * 2.4, fontWeight: pw.FontWeight.normal, fontStyle: pw.FontStyle.italic)),
      pw.SizedBox(height: st.base * 1.6),
      pw.Container(width: 60, height: 2.5, color: _ochre),
      pw.SizedBox(height: st.base * 1.6),
      if (d.family.motto != null)
        pw.Text('“${d.family.motto}”', style: st.body.copyWith(color: white, fontSize: st.base * 1.4, fontStyle: pw.FontStyle.italic)),
      if (d.family.originLocation != null) ...[
        pw.SizedBox(height: 6),
        pw.Text('From ${d.family.originLocation}', style: st.body.copyWith(color: PdfColor.fromInt(0xFFC9CEDD))),
      ],
      pw.Spacer(flex: 3),
      pw.Text(
        [
          '${s.people} people',
          '${s.generations} generations',
          if (s.earliestYear != null) 'since ${s.earliestYear}',
        ].join('  ·  '),
        style: st.small.copyWith(color: PdfColor.fromInt(0xFFC9CEDD), fontSize: st.base),
      ),
      pw.SizedBox(height: 4),
      pw.Text(
        '${d.options.compiledBy == null ? 'Compiled' : 'Compiled by ${d.options.compiledBy}'} · ${_monthNames[now.month - 1]} ${now.year}',
        style: st.small.copyWith(color: PdfColor.fromInt(0xFFC9CEDD), fontSize: st.base),
      ),
    ]),
  );
}

String _storyFallback(BookData d) {
  final s = d.plan.stats;
  final from = d.family.originLocation == null ? '' : ', whose roots are in ${d.family.originLocation}';
  final since = s.earliestYear == null ? '' : ' The earliest birth recorded is in ${s.earliestYear}.';
  return 'This is the book of the ${familyShortName(d.family.name)} family$from. It gathers ${s.people} people across '
      '${s.generations} generations, with the memories the family has shared.$since\n\n'
      'A family’s story is never finished. Add your family’s history in Ìran (Edit family details) and it will open '
      'the next edition of this book.';
}

pw.Widget _atAGlance(BookData d, _Styles st, double width) {
  final s = d.plan.stats;
  final tiles = <(String, String)>[
    ('${s.people}', 'people'),
    ('${s.generations}', 'generations'),
    if (s.earliestYear != null) ('${s.earliestYear}', 'earliest birth'),
    if (s.places > 0) ('${s.places}', 'places'),
    ('${s.memories}', 'memories'),
  ];
  return pw.Row(children: [
    for (final (value, label) in tiles)
      pw.Expanded(
        child: pw.Container(
          margin: const pw.EdgeInsets.only(right: 6),
          padding: const pw.EdgeInsets.symmetric(vertical: 10),
          decoration: pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: _ochre, width: 2))),
          child: pw.Column(children: [
            pw.Text(value, style: st.h2),
            pw.Text(label, style: st.label),
          ]),
        ),
      ),
  ]);
}

/// Splits text into paragraphs, and very long paragraphs at sentence ends, so no single
/// block is taller than a page (a page break can only fall between blocks).
List<String> _paragraphs(String text, {int max = 900}) {
  final out = <String>[];
  for (final para in text.split(RegExp(r'\n\s*\n')).map((p) => p.trim()).where((p) => p.isNotEmpty)) {
    var rest = para.replaceAll(RegExp(r'\s*\n\s*'), ' ');
    while (rest.length > max) {
      var cut = rest.lastIndexOf(RegExp(r'[.!?]\s'), max);
      if (cut < max ~/ 3) cut = rest.lastIndexOf(' ', max);
      if (cut <= 0) cut = max;
      out.add(rest.substring(0, cut + 1).trim());
      rest = rest.substring(cut + 1).trim();
    }
    if (rest.isNotEmpty) out.add(rest);
  }
  return out;
}

List<pw.Widget> _chapter(Chapter c, BookPart part, BookData d, _Styles st, double width) {
  final p = c.person;
  final g = d.graph;
  final hide = d.options.hideLivingDates && p.living;
  final photo = (d.options.includePhotos && p.profilePhotoUrl != null) ? d.images[p.profilePhotoUrl] : null;
  final first = p.preferredName ?? p.firstName;

  String? place(String? s) => (s == null || s.trim().isEmpty) ? null : s.trim();
  final spouses = g.spousesOf(p.id);
  final children = g.childrenOf(p.id);
  final facts = <(String, String)>[
    if (p.fullName != p.displayName) ('Full name', p.fullName),
    if (!hide && p.birthDate != null)
      ('Born', [_longDate(p.birthDate!), place(p.placeOfBirth)].whereType<String>().join(', '))
    else if (place(p.placeOfBirth) != null)
      ('Born in', p.placeOfBirth!),
    if (place(p.hometown) != null) ('Roots', p.hometown!),
    if (place(p.residence) != null) (p.living ? 'Lives in' : 'Lived in', p.residence!),
    if (place(p.occupation) != null) ('Work', p.occupation!),
    if (place(p.education) != null) ('Education', p.education!),
    if (spouses.isNotEmpty)
      ('Married', spouses.map((s) {
        final m = g.marriage(p.id, s.id);
        final ended = m != null && m.endedByChoice
            ? ' (${m.endReason == 'SEPARATED' ? 'separated' : 'divorced'}${m.endDate != null ? ' ${m.endDate!.year}' : ''})'
            : '';
        return '${s.displayName}$ended';
      }).join(', ')),
    if (children.isNotEmpty) ('Children', children.map((x) => x.displayName).join(', ')),
    if (p.deathDate != null)
      ('Passed away', [
        _longDate(p.deathDate!),
        if (ageOn(p, DateTime.now()) != null) 'aged ${ageOn(p, DateTime.now())}',
      ].join(', ')),
  ];

  final factTable = pw.Table(
    columnWidths: {0: const pw.FixedColumnWidth(72), 1: const pw.FlexColumnWidth()},
    children: [
      for (final (k, v) in facts)
        pw.TableRow(children: [
          pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 2.5), child: pw.Text(k, style: st.label)),
          pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 2), child: pw.Text(v, style: st.body)),
        ]),
    ],
  );

  final events = hide
      ? const <LifeEvent>[]
      : buildLifeEvents(g, p, const []).where((e) => e.kind != LifeEventKind.memory).take(24).toList();
  final shown = c.memories.take(BookPlan.memoriesPerChapter).toList();
  final more = c.memories.length - shown.length;
  final years = hide ? '' : p.years;

  return [
    st.kicker(part.title + (years.isEmpty ? '' : '  ·  $years')),
    pw.Text(p.displayName, style: st.h1),
    if (parentage(g, p) != null) pw.Text(parentage(g, p)!, style: st.body.copyWith(color: _muted, fontStyle: pw.FontStyle.italic)),
    if (place(p.nameMeaning) != null) ...[
      pw.SizedBox(height: 4),
      pw.Text('The name $first means “${p.nameMeaning!.trim()}”', style: st.body.copyWith(color: _ochreText, fontStyle: pw.FontStyle.italic)),
    ],
    pw.SizedBox(height: 12),
    pw.Container(width: width, height: 0.8, color: _rule),
    pw.SizedBox(height: 12),
    if (facts.isNotEmpty || photo != null)
      pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        if (photo != null) ...[
          pw.Container(
            width: math.min(120, width * 0.3),
            height: math.min(120, width * 0.3) * 1.2,
            decoration: pw.BoxDecoration(
              borderRadius: pw.BorderRadius.circular(6),
              image: pw.DecorationImage(image: photo, fit: pw.BoxFit.cover),
            ),
          ),
          pw.SizedBox(width: 16),
        ],
        pw.Expanded(child: factTable),
      ]),
    pw.SizedBox(height: 16),
    if (place(p.oriki) != null) ...[
      pw.Text('Oríkì', style: st.h2),
      pw.SizedBox(height: 6),
      pw.Container(
        padding: const pw.EdgeInsets.only(left: 12),
        margin: const pw.EdgeInsets.only(bottom: 12),
        decoration: pw.BoxDecoration(border: pw.Border(left: pw.BorderSide(color: _ochre, width: 2))),
        child: pw.Text(p.oriki!.trim(), style: st.body.copyWith(fontStyle: pw.FontStyle.italic, lineSpacing: st.base * 0.6)),
      ),
    ],
    if (place(p.biography) != null) ...[
      pw.Text(p.living ? 'About $first' : '$first’s story', style: st.h2),
      pw.SizedBox(height: 6),
      ..._paragraphs(p.biography!).map(st.para),
    ] else if (!p.living)
      pw.Text('No one has written $first’s story yet. Add it in Ìran and it will appear in the next edition.',
          style: st.body.copyWith(color: _muted, fontStyle: pw.FontStyle.italic)),
    if (events.length > 1) ...[
      pw.SizedBox(height: 14),
      pw.Text('A life in moments', style: st.h2),
      pw.SizedBox(height: 6),
      for (final e in events)
        pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.SizedBox(
            width: 70,
            child: pw.Text(e.date == null ? '' : '${e.date!.year}', style: st.bodyBold.copyWith(color: _ochreText)),
          ),
          pw.Expanded(
            child: pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 4),
              child: pw.RichText(
                text: pw.TextSpan(children: [
                  pw.TextSpan(text: e.title, style: st.body),
                  if (e.detail != null) pw.TextSpan(text: ' · ${e.detail}', style: st.body.copyWith(color: _muted)),
                  if (e.date != null && ageAt(p, e.date!) != null && e.kind != LifeEventKind.born)
                    pw.TextSpan(text: '  (age ${ageAt(p, e.date!)})', style: st.label),
                ]),
              ),
            ),
          ),
        ]),
    ],
    if (shown.isNotEmpty) ...[
      pw.SizedBox(height: 14),
      pw.Text('Memories', style: st.h2),
      pw.SizedBox(height: 6),
      for (final m in shown) ..._memory(m, d, st, width),
      if (more > 0) pw.Text('…and $more more ${more == 1 ? 'memory' : 'memories'} of $first in Ìran.', style: st.small),
    ],
  ];
}

List<pw.Widget> _memory(Memory m, BookData d, _Styles st, double width) {
  final photos = d.options.includePhotos
      ? m.media
          .where((x) => x.kind == 'PHOTO')
          .take(2)
          .map((x) => d.images[x.thumbnailUrl ?? x.url])
          .whereType<pw.ImageProvider>()
          .toList()
      : const <pw.ImageProvider>[];
  final sounds = m.media.where((x) => x.kind == 'AUDIO').length;
  final videos = m.media.where((x) => x.kind == 'VIDEO').length;
  final meta = [
    if (m.memoryDate != null) _longDate(m.memoryDate!),
    if (m.place != null) m.place!,
    if (m.createdByName != null) 'shared by ${m.createdByName}',
  ].join(' · ');
  final story = m.story == null ? <String>[] : _paragraphs(m.story!.length > 1500 ? '${m.story!.substring(0, 1500).trimRight()}…' : m.story!);
  final photoW = photos.length == 1 ? width * 0.6 : (width - 8) / 2;

  return [
    pw.Container(
      margin: const pw.EdgeInsets.only(top: 6, bottom: 2),
      padding: const pw.EdgeInsets.only(left: 10),
      decoration: pw.BoxDecoration(border: pw.Border(left: pw.BorderSide(color: _ochre, width: 2))),
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Text(m.title, style: st.bodyBold),
        if (meta.isNotEmpty) pw.Text(meta, style: st.label),
      ]),
    ),
    for (final s in story)
      pw.Padding(padding: const pw.EdgeInsets.only(left: 12), child: st.para(s)),
    if (photos.isNotEmpty)
      pw.Padding(
        padding: const pw.EdgeInsets.only(left: 12, bottom: 8),
        child: pw.Row(children: [
          for (final (i, img) in photos.indexed) ...[
            if (i > 0) pw.SizedBox(width: 8),
            pw.ClipRRect(
              horizontalRadius: 4,
              verticalRadius: 4,
              child: pw.Image(img, width: photoW - 12, height: (photoW - 12) * 0.68, fit: pw.BoxFit.cover),
            ),
          ],
        ]),
      ),
    if (sounds + videos > 0)
      pw.Padding(
        padding: const pw.EdgeInsets.only(left: 12, bottom: 6),
        child: pw.Text(
          'In the app: ${[
            if (sounds > 0) '$sounds voice ${sounds == 1 ? 'note' : 'notes'}',
            if (videos > 0) '$videos ${videos == 1 ? 'video' : 'videos'}',
          ].join(' and ')}',
          style: st.label,
        ),
      ),
  ];
}

List<pw.Widget> _mapPage(FamilyMap map, _Styles st, double width, bool a5) {
  final h = width * (a5 ? 0.95 : 0.8);
  final proj = PlaceProjection.fit([for (final p in map.places) (lat: p.lat, lng: p.lng)], width, h, pad: 30);
  final maxTotal = map.places.fold<int>(1, (m, p) => math.max(m, p.total));
  final labelled = ([...map.places]..sort((a, b) => b.total.compareTo(a.total))).take(12).toList();

  double radius(MapPlace p) => 3 + 7 * math.sqrt(p.total / maxTotal);

  final figure = pw.Container(
    width: width,
    height: h,
    decoration: pw.BoxDecoration(color: PdfColor.fromInt(0xFFF1ECE1), borderRadius: pw.BorderRadius.circular(6)),
    child: pw.Stack(children: [
      pw.CustomPaint(
        size: PdfPoint(width, h),
        painter: (canvas, size) {
          // PDF y grows upwards: flip.
          double fy(double y) => size.y - y;
          for (final r in map.routes) {
            final a = map.byKey[r.fromKey], b = map.byKey[r.toKey];
            if (a == null || b == null) continue;
            final p0 = proj.project(a.lat, a.lng), p2 = proj.project(b.lat, b.lng);
            final dx = p2.x - p0.x, dy = p2.y - p0.y;
            // Bend the line to one side so return journeys don't overlap.
            final cx = (p0.x + p2.x) / 2 - dy * 0.2, cy = (p0.y + p2.y) / 2 + dx * 0.2;
            final gen = r.generations.isEmpty ? 1 : r.generations.reduce(math.min);
            canvas
              ..setStrokeColor(PdfColor.fromInt(generationColour(gen)))
              ..setLineWidth(math.min(4.0, 0.8 + r.people * 0.5))
              ..moveTo(p0.x, fy(p0.y))
              ..curveTo(
                p0.x + 2 / 3 * (cx - p0.x), fy(p0.y + 2 / 3 * (cy - p0.y)),
                p2.x + 2 / 3 * (cx - p2.x), fy(p2.y + 2 / 3 * (cy - p2.y)),
                p2.x, fy(p2.y),
              )
              ..strokePath();
          }
          for (final p in map.places) {
            final q = proj.project(p.lat, p.lng);
            canvas
              ..setFillColor(_indigo)
              ..drawEllipse(q.x, fy(q.y), radius(p), radius(p))
              ..fillPath()
              ..setStrokeColor(PdfColors.white)
              ..setLineWidth(1)
              ..drawEllipse(q.x, fy(q.y), radius(p), radius(p))
              ..strokePath();
          }
        },
      ),
      for (final p in labelled)
        pw.Positioned(
          left: math.min(width - 90, proj.project(p.lat, p.lng).x + radius(p) + 2),
          top: math.max(0, proj.project(p.lat, p.lng).y - 6),
          child: pw.Text(p.label.split(',').first, style: st.label.copyWith(color: _ink)),
        ),
    ]),
  );

  final gens = {for (final r in map.routes) ...r.generations}.toList()..sort();
  final rows = [...map.places]..sort((a, b) => b.total.compareTo(a.total));
  return [
    st.kicker('Journeys'),
    pw.Text('Where we come from', style: st.h1),
    pw.Text('Roots → birthplace → where people live now. Places are drawn by latitude and longitude; '
        'bigger dots mean more of the family.', style: st.small),
    pw.SizedBox(height: 10),
    figure,
    if (gens.isNotEmpty) ...[
      pw.SizedBox(height: 8),
      pw.Wrap(spacing: 12, runSpacing: 4, children: [
        for (final g in gens.take(6))
          pw.Row(mainAxisSize: pw.MainAxisSize.min, children: [
            pw.Container(width: 14, height: 3, color: PdfColor.fromInt(generationColour(g))),
            pw.SizedBox(width: 4),
            pw.Text('${ordinal(g)} generation', style: st.label),
          ]),
      ]),
    ],
    pw.SizedBox(height: 14),
    pw.TableHelper.fromTextArray(
      headers: ['Place', 'Roots', 'Born', 'Lives now'],
      data: [
        for (final p in rows.take(30)) [p.label, '${p.roots}', '${p.born}', '${p.livesNow}'],
      ],
      headerStyle: st.label.copyWith(fontWeight: pw.FontWeight.bold, color: _indigo),
      cellStyle: st.body.copyWith(fontSize: st.base * 0.9),
      headerDecoration: pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: _ochre, width: 1.5))),
      rowDecoration: pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: _rule, width: 0.5))),
      cellAlignments: {1: pw.Alignment.center, 2: pw.Alignment.center, 3: pw.Alignment.center},
      border: null,
    ),
  ];
}
