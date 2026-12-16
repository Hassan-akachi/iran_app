import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../data/models.dart';
import 'tree_layout.dart';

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
  const PrintOptions({this.paper = Paper.a3, this.poster = false, this.hideLivingDates = true});

  final Paper paper;

  /// Split a big tree over several pages (to tape together) instead of shrinking it onto one.
  final bool poster;

  /// Leave out birth years of living relatives (a printed tree gets pinned on walls and shared).
  final bool hideLivingDates;
}

/// Pick paper and privacy, then open the preview, which has Print, Share and Save as PDF.
Future<void> showPrintTree(BuildContext context, {required MyFamily family, required FamilyGraphData graph}) async {
  final options = await showModalBottomSheet<PrintOptions>(
    context: context,
    showDragHandle: true,
    builder: (_) => _PrintSheet(graph: graph),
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
  final layout = TreeLayout.compute(graph);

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

  final doc = pw.Document(title: '${family.name} family tree', author: 'Ìran', theme: theme);
  final today = DateTime.now();
  final printed = '${today.day} ${_months[today.month - 1]} ${today.year}';

  for (var r = 0; r < rows; r++) {
    for (var c = 0; c < cols; c++) {
      final offset = Offset(c * areaW, r * areaH); // which part of the scaled tree this page shows
      doc.addPage(pw.Page(
        pageFormat: format,
        margin: const pw.EdgeInsets.all(_margin),
        build: (_) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          _headerBlock(family, graph, printed, cols * rows > 1 ? 'Page ${r * cols + c + 1} of ${cols * rows} '
              '(row ${r + 1}, column ${c + 1})' : null),
          pw.SizedBox(
            width: areaW,
            height: areaH,
            child: pw.Stack(overflow: pw.Overflow.clip, children: [
              pw.Positioned(
                left: 0,
                top: 0,
                child: pw.CustomPaint(
                  size: PdfPoint(areaW, areaH),
                  painter: (canvas, size) => _lines(canvas, size, layout, scale, offset),
                ),
              ),
              for (final p in graph.people)
                if (_visible(layout.positions[p.id], scale, offset, areaW, areaH))
                  pw.Positioned(
                    left: layout.positions[p.id]!.dx * scale - offset.dx,
                    top: layout.positions[p.id]!.dy * scale - offset.dy,
                    child: _card(p, scale,
                        me: p.id == family.myPersonId,
                        marriedIn: layout.marriedIn.contains(p.id),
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
}) {
  final layout = TreeLayout.compute(graph);
  final s = math.min(width / layout.size.width, height / layout.size.height);
  final w = layout.size.width * s, h = layout.size.height * s;
  return pw.SizedBox(
    width: w,
    height: h,
    child: pw.Stack(children: [
      pw.Positioned(
        left: 0,
        top: 0,
        child: pw.CustomPaint(
          size: PdfPoint(w, h),
          painter: (canvas, size) => _lines(canvas, size, layout, s, Offset.zero),
        ),
      ),
      for (final p in graph.people)
        if (layout.positions[p.id] != null)
          pw.Positioned(
            left: layout.positions[p.id]!.dx * s,
            top: layout.positions[p.id]!.dy * s,
            child: _card(p, s,
                me: false, marriedIn: layout.marriedIn.contains(p.id), hideDates: hideLivingDates && p.living),
          ),
    ]),
  );
}

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

final _indigo = PdfColor.fromInt(0xFF1E2A5A);
final _ochre = PdfColor.fromInt(0xFFE0A63A);
final _ochreText = PdfColor.fromInt(0xFFA8741A);
final _muted = PdfColor.fromInt(0xFF737A88);
final _line = PdfColor.fromInt(0xFFB9BDC7);
final _cardFill = PdfColor.fromInt(0xFFFFFFFF);
final _marriedInFill = PdfColor.fromInt(0xFFF5F2EC);
final _raised = PdfColor.fromInt(0xFF5B6BB5);

bool _visible(Offset? pos, double scale, Offset offset, double w, double h) {
  if (pos == null) return false;
  final x = pos.dx * scale - offset.dx, y = pos.dy * scale - offset.dy;
  return x + TreeLayout.cardWidth * scale > 0 && x < w && y + TreeLayout.cardHeight * scale > 0 && y < h;
}

pw.Widget _headerBlock(MyFamily family, FamilyGraphData graph, String printed, String? page) {
  final sub = [
    if (family.motto != null) '“${family.motto}”',
    if (family.originLocation != null) family.originLocation!,
    '${graph.people.length} people · ${graph.generations} generations',
  ].join('  ·  ');
  return pw.SizedBox(
    height: _header,
    child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
      pw.Expanded(
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text('The ${family.name} family', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: _indigo)),
          pw.SizedBox(height: 3),
          pw.Text(sub, style: pw.TextStyle(fontSize: 9, color: _muted)),
        ]),
      ),
      pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
        pw.Text('Printed from Ìran · $printed', style: pw.TextStyle(fontSize: 8, color: _muted)),
        if (page != null) pw.Text(page, style: pw.TextStyle(fontSize: 8, color: _muted)),
        pw.SizedBox(height: 4),
        pw.Row(mainAxisSize: pw.MainAxisSize.min, children: [
          pw.Container(width: 14, height: 2.5, color: _ochre),
          pw.SizedBox(width: 4),
          pw.Text('married', style: pw.TextStyle(fontSize: 8, color: _muted)),
          pw.SizedBox(width: 10),
          pw.Container(width: 14, height: 1.5, color: _line),
          pw.SizedBox(width: 4),
          pw.Text('parent – child', style: pw.TextStyle(fontSize: 8, color: _muted)),
          pw.SizedBox(width: 10),
          pw.Container(width: 14, height: 1.5, color: _raised),
          pw.SizedBox(width: 4),
          pw.Text('adopted or fostered (dashed)', style: pw.TextStyle(fontSize: 8, color: _muted)),
          pw.SizedBox(width: 10),
          pw.Text('- - - divorced', style: pw.TextStyle(fontSize: 8, color: _ochreText)),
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

  stroke(layout.connectors, _line, math.max(0.5, 2 * s));
  stroke(layout.raisedLinks, _raised, math.max(0.5, 2 * s));
  stroke(layout.marriages, _ochre, math.max(0.8, 3 * s));
}

pw.Widget _card(Person p, double s, {required bool me, required bool marriedIn, required bool hideDates}) {
  final years = hideDates ? '' : p.years;
  return pw.Container(
    width: TreeLayout.cardWidth * s,
    height: TreeLayout.cardHeight * s,
    padding: pw.EdgeInsets.symmetric(horizontal: 8 * s, vertical: 6 * s),
    decoration: pw.BoxDecoration(
      color: marriedIn ? _marriedInFill : _cardFill,
      borderRadius: pw.BorderRadius.circular(10 * s),
      border: pw.Border.all(color: me ? _ochre : (p.living ? _indigo : _muted), width: (me ? 3 : 1.2) * s),
    ),
    child: pw.Column(
      mainAxisAlignment: pw.MainAxisAlignment.center,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          p.displayName,
          maxLines: 2,
          style: pw.TextStyle(fontSize: 14 * s, fontWeight: pw.FontWeight.bold, color: p.living ? _indigo : _muted),
        ),
        if (years.isNotEmpty) ...[
          pw.SizedBox(height: 2 * s),
          pw.Text(years, style: pw.TextStyle(fontSize: 11 * s, color: _muted)),
        ],
        if (me) pw.Text('You', style: pw.TextStyle(fontSize: 10 * s, color: _ochreText, fontWeight: pw.FontWeight.bold)),
      ],
    ),
  );
}

class _PrintSheet extends StatefulWidget {
  const _PrintSheet({required this.graph});

  final FamilyGraphData graph;

  @override
  State<_PrintSheet> createState() => _PrintSheetState();
}

class _PrintSheetState extends State<_PrintSheet> {
  late final TreeLayout _layout = TreeLayout.compute(widget.graph);
  Paper _paper = Paper.a3;
  bool _poster = false;
  bool _hideLiving = true;

  @override
  Widget build(BuildContext context) {
    // Name size on paper: 14 px on screen × scale. Under ~5 pt is hard to read.
    final namePt = 14 * fitScale(_layout, _paper);
    final tooSmall = !_poster && namePt < 5;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Print the tree', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text('${widget.graph.people.length} people · ${widget.graph.generations} generations',
              style: const TextStyle(color: Colors.grey)),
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
            onPressed: () => Navigator.of(context)
                .pop(PrintOptions(paper: _paper, poster: _poster, hideLivingDates: _hideLiving)),
            icon: const Icon(Icons.print_outlined),
            label: const Text('Preview'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          ),
          const SizedBox(height: 6),
          const Text('From the preview you can print, share, or save as PDF.',
              textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 12)),
        ]),
      ),
    );
  }
}
