import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../data/models.dart';
import '../../l10n/l10n.dart';
import 'scope_picker.dart';
import 'tree_layout.dart';
import 'tree_scope.dart';
import 'tree_style.dart';

enum Paper {
  a4('A4', PdfPageFormat.a4),
  a3('A3', PdfPageFormat.a3),
  a2('A2', PdfPageFormat(420 * PdfPageFormat.mm, 594 * PdfPageFormat.mm));

  const Paper(this.label, this.format);
  final String label;
  final PdfPageFormat format;
}

/// Options for the printed tree.
class PrintOptions {
  const PrintOptions({
    this.paper = Paper.a3,
    this.poster = false,
    this.hideLivingDates = true,
    this.scope = TreeScope.everyone,
    this.scopeLabel,
  });

  /// Who is on the poster: the whole family, a household, a connection, a custom selection.
  final TreeScope scope;

  /// Printed under the title, e.g. "Mama Iyabode’s household" (null for the whole family).
  final String? scopeLabel;

  final Paper paper;

  /// Split a big tree over several pages (to tape together) instead of shrinking it onto one.
  final bool poster;

  /// Leave out birth years of living relatives (a printed tree gets pinned on walls and shared).
  final bool hideLivingDates;
}

/// Pick paper and privacy, then open the preview, which has Print, Share and Save as PDF.
/// [scope] starts as what the tree shows; the sheet can change it.
Future<void> showPrintTree(BuildContext context,
    {required MyFamily family, required FamilyGraphData graph, TreeScope scope = TreeScope.everyone, String? me}) async {
  final options = await showModalBottomSheet<PrintOptions>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _PrintSheet(graph: graph, scope: scope, me: me),
  );
  if (options == null || !context.mounted) return;
  await Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => Scaffold(
      appBar: AppBar(title: const Text('Printable tree')),
      body: PdfPreview(
        build: (_) => buildTreePdf(family: family, graph: graph, options: options),
        pdfFileName: '${family.name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-')}-tree.pdf',
        canChangePageFormat: false,
        canChangeOrientation: false,
        canDebug: false,
      ),
    ),
  ));
}

/// How small the text gets when the whole tree goes on one page of [paper].
/// Used by the sheet to suggest a bigger paper or poster mode.
double fitScale(TreeLayout layout, Paper paper) {
  final page = _landscapeIfWide(paper.format, layout.size);
  final w = page.width - 2 * _margin;
  final h = page.height - 2 * _margin - _header;
  return math.min(w / layout.size.width, h / layout.size.height);
}

const _margin = 28.0;
const _header = 56.0;

/// Smallest scale for poster pages: names come out at roughly 6 pt, readable on a wall.
const _posterScale = 0.45;

PdfPageFormat _landscapeIfWide(PdfPageFormat f, Size tree) =>
    tree.width > tree.height ? f.landscape : f.portrait;

/// Draws the same layout as the on-screen tree (same positions, lines and card styles) as vector
/// PDF, so it prints sharp at any size. Everything happens on the device; the server isn't involved.
Future<Uint8List> buildTreePdf({
  required MyFamily family,
  required FamilyGraphData graph,
  required PrintOptions options,
}) async {
  graph = options.scope.apply(graph, me: family.myPersonId);
  final layout = TreeLayout.compute(graph);
  final background = await treeBackgroundImage();

  // Noto Sans has Yorùbá letters (ẹ ọ ṣ and tone marks); the built-in PDF fonts don't.
  pw.ThemeData theme;
  try {
    theme = pw.ThemeData.withFont(
      base: await PdfGoogleFonts.notoSansRegular(),
      bold: await PdfGoogleFonts.notoSansBold(),
      italic: await PdfGoogleFonts.notoSansItalic(),
    );
  } catch (_) {
    theme = pw.ThemeData(); // offline: built-in font, some accents may be missing
  }

  final format = _landscapeIfWide(options.paper.format, layout.size);
  final areaW = format.width - 2 * _margin;
  final areaH = format.height - 2 * _margin - _header;
  final fit = math.min(areaW / layout.size.width, areaH / layout.size.height);
  final scale = options.poster ? math.max(fit, _posterScale) : fit;
  final cols = options.poster ? (layout.size.width * scale / areaW).ceil() : 1;
  final rows = options.poster ? (layout.size.height * scale / areaH).ceil() : 1;

  final doc = pw.Document(title: '${familyShortName(family.name)} family tree', author: 'Ìran', theme: theme);
  final today = DateTime.now();
  final printed = '${today.day} ${_months[today.month - 1]} ${today.year}';

  for (var r = 0; r < rows; r++) {
    for (var c = 0; c < cols; c++) {
      final offset = Offset(c * areaW, r * areaH); // which part of the scaled tree this page shows
      doc.addPage(pw.Page(
        pageFormat: format,
        margin: const pw.EdgeInsets.all(_margin),
        build: (_) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          _headerBlock(family, graph, printed, options.scopeLabel, cols * rows > 1 ? 'Page ${r * cols + c + 1} of ${cols * rows} '
              '(row ${r + 1}, column ${c + 1})' : null),
          pw.SizedBox(
            width: areaW,
            height: areaH,
            child: pw.Stack(overflow: pw.Overflow.clip, children: [
              if (background != null) _background(background, layout.size, scale, offset),
              pw.Positioned(
                left: 0,
                top: 0,
                child: pw.CustomPaint(
                  size: PdfPoint(areaW, areaH),
                  painter: (canvas, size) => _lines(canvas, size, layout, scale, offset),
                ),
              ),
              ..._pills(layout, scale, offset),
              for (final p in graph.people)
                if (_visible(layout.positions[p.id], scale, offset, areaW, areaH))
                  pw.Positioned(
                    left: layout.positions[p.id]!.dx * scale - offset.dx,
                    top: layout.positions[p.id]!.dy * scale - offset.dy,
                    child: _card(p, scale,
                        me: p.id == family.myPersonId,
                        marriedIn: layout.marriedIn.contains(p.id),
                        founder: layout.founders.contains(p.id),
                        hideDates: options.hideLivingDates && p.living),
                  ),
            ]),
          ),
        ]),
      ));
    }
  }
  return doc.save();
}

/// The whole tree shrunk to fit [width] × [height] (used by the family book).
pw.Widget treeFigure({
  required MyFamily family,
  required FamilyGraphData graph,
  required double width,
  required double height,
  required bool hideLivingDates,
  pw.ImageProvider? background,
}) {
  final layout = TreeLayout.compute(graph);
  final s = math.min(width / layout.size.width, height / layout.size.height);
  final w = layout.size.width * s, h = layout.size.height * s;
  return pw.SizedBox(
    width: w,
    height: h,
    child: pw.Stack(children: [
      if (background != null) _background(background, layout.size, s, Offset.zero),
      pw.Positioned(
        left: 0,
        top: 0,
        child: pw.CustomPaint(
          size: PdfPoint(w, h),
          painter: (canvas, size) => _lines(canvas, size, layout, s, Offset.zero),
        ),
      ),
      ..._pills(layout, s, Offset.zero),
      for (final p in graph.people)
        if (layout.positions[p.id] != null)
          pw.Positioned(
            left: layout.positions[p.id]!.dx * s,
            top: layout.positions[p.id]!.dy * s,
            child: _card(p, s,
                me: false,
                marriedIn: layout.marriedIn.contains(p.id),
                founder: layout.founders.contains(p.id),
                hideDates: hideLivingDates && p.living),
          ),
    ]),
  );
}

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// The illustrated tree drawn faintly behind the cards, as on screen. Null if it can't be read.
Future<pw.ImageProvider?> treeBackgroundImage() async {
  try {
    final data = await rootBundle.load('assets/tree/tree_background.png');
    return pw.MemoryImage(data.buffer.asUint8List());
  } catch (_) {
    return null;
  }
}

/// Same placement as the screen (TREE_REDESIGN.md section 3): as tall as the tree, at most
/// 1.9 × as wide as tall, centred. Paper is white, so plain transparency stands in for the
/// screen's multiply blend.
pw.Widget _background(pw.ImageProvider image, Size tree, double s, Offset o) {
  final w = math.max(0.0, math.min(tree.width - 80, tree.height * 1.9));
  return pw.Positioned(
    left: (tree.width - w) / 2 * s - o.dx,
    top: -o.dy,
    child: pw.Opacity(
      opacity: 0.22,
      child: pw.Image(image, width: w * s, height: tree.height * s, fit: pw.BoxFit.fill),
    ),
  );
}

PdfColor _pdf(Color c) => PdfColor.fromInt(c.toARGB32());

final _indigo = _pdf(TreeColors.indigo);
final _gold = _pdf(TreeColors.gold);
final _muted = _pdf(TreeColors.dates);
final _line = _pdf(TreeColors.connector);
final _cardFill = _pdf(TreeColors.card);
final _cardBorder = _pdf(TreeColors.cardBorder);
final _raised = _pdf(TreeColors.raised);

/// "1st marriage" pills over a founder's partners.
List<pw.Widget> _pills(TreeLayout layout, double s, Offset o) => [
      for (final pill in layout.pills)
        pw.Positioned(
          left: (pill.center.dx - 60) * s - o.dx,
          top: (pill.center.dy - TreeLayout.pillHeight / 2) * s - o.dy,
          child: pw.SizedBox(
            width: 120 * s,
            height: TreeLayout.pillHeight * s,
            child: pw.Center(
              child: pw.Container(
                padding: pw.EdgeInsets.symmetric(horizontal: 8 * s, vertical: 3 * s),
                decoration: pw.BoxDecoration(
                    color: _pdf(TreeColors.marriage(pill.order)), borderRadius: pw.BorderRadius.circular(10 * s)),
                child: pw.Text(_ordinalMarriage(pill.order),
                    style: pw.TextStyle(fontSize: 10.5 * s, color: PdfColors.white, fontWeight: pw.FontWeight.bold)),
              ),
            ),
          ),
        ),
    ];

String _ordinalMarriage(int n) => switch (n) {
      1 => '1st marriage',
      2 => '2nd marriage',
      3 => '3rd marriage',
      _ => '${n}th marriage',
    };

bool _visible(Offset? pos, double scale, Offset offset, double w, double h) {
  if (pos == null) return false;
  final x = pos.dx * scale - offset.dx, y = pos.dy * scale - offset.dy;
  return x + TreeLayout.cardWidth * scale > 0 && x < w && y + TreeLayout.cardHeight * scale > 0 && y < h;
}

pw.Widget _headerBlock(MyFamily family, FamilyGraphData graph, String printed, String? scopeLabel, String? page) {
  final sub = [
    if (scopeLabel != null) scopeLabel,
    if (family.motto != null) '“${family.motto}”',
    if (family.originLocation != null) family.originLocation!,
    '${graph.people.length} people · ${graph.generations} generations',
  ].join('  ·  ');
  return pw.SizedBox(
    height: _header,
    child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
      pw.Expanded(
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text('The ${familyShortName(family.name)} family', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: _indigo)),
          pw.SizedBox(height: 3),
          pw.Text(sub, style: pw.TextStyle(fontSize: 9, color: _muted)),
        ]),
      ),
      pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
        pw.Text('Printed from Ìran · $printed', style: pw.TextStyle(fontSize: 8, color: _muted)),
        if (page != null) pw.Text(page, style: pw.TextStyle(fontSize: 8, color: _muted)),
        pw.SizedBox(height: 4),
        pw.Row(mainAxisSize: pw.MainAxisSize.min, children: [
          for (final (i, label) in [(1, '1st'), (2, '2nd'), (3, '3rd'), (4, '4th'), (0, 'only marriage')]) ...[
            pw.Container(width: 12, height: 2.5, color: _pdf(TreeColors.marriage(i))),
            pw.SizedBox(width: 3),
            pw.Text(label, style: pw.TextStyle(fontSize: 8, color: _muted)),
            pw.SizedBox(width: 8),
          ],
          pw.Container(width: 14, height: 1.5, color: _line),
          pw.SizedBox(width: 4),
          pw.Text('parent – child', style: pw.TextStyle(fontSize: 8, color: _muted)),
          pw.SizedBox(width: 10),
          pw.Container(width: 14, height: 1.5, color: _raised),
          pw.SizedBox(width: 4),
          pw.Text('adopted or fostered (dashed)', style: pw.TextStyle(fontSize: 8, color: _muted)),
          pw.SizedBox(width: 10),
          pw.Text('- - - divorced or separated', style: pw.TextStyle(fontSize: 8, color: _muted)),
        ]),
      ]),
    ]),
  );
}

/// Connectors and marriage lines. PDF drawing has its origin at the BOTTOM-left, so y is flipped.
/// Dashed: divorce (ochre) and adoptive/foster links (indigo).
void _lines(PdfGraphics canvas, PdfPoint size, TreeLayout layout, double s, Offset o) {
  double x(double v) => v * s - o.dx;
  double y(double v) => size.y - (v * s - o.dy);

  void stroke(Iterable<TreeLine> lines, PdfColor color, double width) {
    for (final dashed in [false, true]) {
      final batch = lines.where((l) => l.dashed == dashed).toList();
      if (batch.isEmpty) continue;
      canvas
        ..setStrokeColor(color)
        ..setLineWidth(width)
        ..setLineDashPattern(dashed ? [math.max(2, 8 * s), math.max(1.5, 6 * s)] : []);
      for (final line in batch) {
        canvas.moveTo(x(line.points.first.dx), y(line.points.first.dy));
        for (final p in line.points.skip(1)) {
          canvas.lineTo(x(p.dx), y(p.dy));
        }
      }
      canvas.strokePath();
    }
    canvas.setLineDashPattern([]);
  }

  stroke(layout.connectors, _line, math.max(0.4, 1.5 * s));
  stroke(layout.raisedLinks, _raised, math.max(0.5, 2 * s));
  // One colour per marriage order: 1st blue, 2nd green, 3rd orange, 4th purple, only gold.
  final byOrder = <int, List<TreeLine>>{};
  for (final m in layout.marriages) {
    (byOrder[m.order ?? 0] ??= []).add(m);
  }
  byOrder.forEach((order, lines) => stroke(lines, _pdf(TreeColors.marriage(order)), math.max(0.8, 3 * s)));
}

/// The same card as on screen: avatar circle with initials on top, name, years and a cross
/// for those who have passed. Photos aren't fetched for printing (it would need the network).
pw.Widget _card(Person p, double s,
    {required bool me, required bool marriedIn, required bool hideDates, bool founder = false}) {
  final years = hideDates ? '' : p.years;
  final avatarBg = !p.living ? _pdf(TreeColors.deceased) : marriedIn ? _pdf(TreeColors.marriedIn) : _indigo;
  final avatarFg = marriedIn && p.living ? _pdf(TreeColors.marriedInText) : PdfColors.white;
  return pw.Container(
    width: TreeLayout.cardWidth * s,
    height: TreeLayout.cardHeight * s,
    padding: pw.EdgeInsets.fromLTRB(4 * s, 8 * s, 4 * s, 0),
    decoration: pw.BoxDecoration(
      color: _cardFill,
      borderRadius: pw.BorderRadius.circular(16 * s),
      border: pw.Border.all(
          color: founder ? _gold : (me ? _indigo : _cardBorder), width: (founder || me ? 2 : 1) * s),
    ),
    child: pw.Column(children: [
      pw.Container(
        width: 50 * s,
        height: 50 * s,
        alignment: pw.Alignment.center,
        decoration: pw.BoxDecoration(
          color: avatarBg,
          shape: pw.BoxShape.circle,
          border: founder ? pw.Border.all(color: _gold, width: 2 * s) : null,
        ),
        child: pw.Text(p.initials,
            style: pw.TextStyle(fontSize: 15 * s, color: avatarFg, fontWeight: pw.FontWeight.bold)),
      ),
      pw.SizedBox(height: 6 * s),
      pw.Text(p.displayName,
          maxLines: 2,
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(fontSize: 12.5 * s, fontWeight: pw.FontWeight.bold)),
      if (years.isNotEmpty || !p.living)
        pw.Text('$years${p.living ? '' : ' †'}', style: pw.TextStyle(fontSize: 10.5 * s, color: _muted)),
      if (me) pw.Text('You', style: pw.TextStyle(fontSize: 9 * s, color: _indigo, fontWeight: pw.FontWeight.bold)),
    ]),
  );
}

class _PrintSheet extends StatefulWidget {
  const _PrintSheet({required this.graph, required this.scope, this.me});

  final FamilyGraphData graph;
  final TreeScope scope;
  final String? me;

  @override
  State<_PrintSheet> createState() => _PrintSheetState();
}

class _PrintSheetState extends State<_PrintSheet> {
  late TreeScope _scope = widget.scope;
  late FamilyGraphData _shown = _scope.apply(widget.graph, me: widget.me);
  late TreeLayout _layout = TreeLayout.compute(_shown);
  Paper _paper = Paper.a3;

  void _setScope(TreeScope s) => setState(() {
        _scope = s;
        if (s.problem(me: widget.me) != null) return;
        _shown = s.apply(widget.graph, me: widget.me);
        _layout = TreeLayout.compute(_shown);
      });
  bool _poster = false;
  bool _hideLiving = true;

  @override
  Widget build(BuildContext context) {
    // Name size on paper: 14 px on screen × scale. Under ~5 pt is hard to read.
    final namePt = 12.5 * fitScale(_layout, _paper);
    final ready = _scope.problem(me: widget.me) == null;
    final tooSmall = !_poster && namePt < 5;
    return SafeArea(
      child: ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.88),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Print the tree', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text('${_shown.people.length} people · ${_shown.generations} generations',
              style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),
          Text(context.l10n.printWho, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          ScopePicker(graph: widget.graph, value: _scope, me: widget.me, onChanged: _setScope),
          const SizedBox(height: 16),
          const Text('Paper', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          SegmentedButton<Paper>(
            showSelectedIcon: false,
            segments: [for (final p in Paper.values) ButtonSegment(value: p, label: Text(p.label))],
            selected: {_paper},
            onSelectionChanged: (s) => setState(() => _paper = s.first),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Poster (several pages)'),
            subtitle: const Text('Keeps names readable on big trees; tape the pages together'),
            value: _poster,
            onChanged: (v) => setState(() => _poster = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Hide dates of living relatives'),
            subtitle: const Text('A printed tree gets pinned up and passed around'),
            value: _hideLiving,
            onChanged: (v) => setState(() => _hideLiving = v),
          ),
          if (tooSmall)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'On one ${_paper.label} page the names would be about ${namePt.toStringAsFixed(1)} pt, which is '
                'too small to read. Pick a bigger paper or turn on Poster.',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: !ready
                ? null
                : () => Navigator.of(context).pop(PrintOptions(
                      paper: _paper,
                      poster: _poster,
                      hideLivingDates: _hideLiving,
                      scope: _scope,
                      scopeLabel:
                          _scope.isEveryone ? null : ScopePicker.describe(context, widget.graph, _scope, me: widget.me),
                    )),
            icon: const Icon(Icons.print_outlined),
            label: const Text('Preview'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          ),
          const SizedBox(height: 6),
          const Text('From the preview you can print, share, or save as PDF.',
              textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 12)),
        ]),
      ),
      ),
    );
  }
}
