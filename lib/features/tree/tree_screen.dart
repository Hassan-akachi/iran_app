import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'person_avatar.dart';
import 'person_card.dart';
import 'person_details.dart';
import 'person_form_screen.dart';
import 'print_tree.dart';
import 'tree_filter.dart';
import '../families/invite_sheet.dart';
import 'tree_layout.dart';
import 'tree_scope.dart';
import 'tree_style.dart';
import 'scope_picker.dart';
import '../families/family_logo.dart';
import '../../l10n/l10n.dart';

/// The main screen: a zoomable, pannable family tree (pinch / scroll / drag),
/// tap a person to see their details.
/// Widgets the first-run tour points at (see FamilyHomeScreen).
class TreeTourKeys {
  final canvas = GlobalKey(debugLabel: 'tour-canvas');
  final card = GlobalKey(debugLabel: 'tour-card');
  final search = GlobalKey(debugLabel: 'tour-search');
  final controls = GlobalKey(debugLabel: 'tour-controls');
}

class TreeScreen extends ConsumerWidget {
  const TreeScreen({
    super.key,
    required this.family,
    this.onFamilyChanged,
    this.tourKeys,
    this.onReady,
    this.wideFrame = false,
    this.onShowDetails,
  });

  final MyFamily family;

  /// Wide screens (≥ 1100 px): the tree draws its own top bar (family, search, language, ⓘ, you).
  final bool wideFrame;

  /// The ⓘ button in the top bar: the family sheet (story, dues, book, words, GEDCOM).
  final VoidCallback? onShowDetails;
  final TreeTourKeys? tourKeys;

  /// Called once the tree is laid out and fitted on screen (the tour starts then).
  final VoidCallback? onReady;

  /// Called after "This is me" links the account to a profile.
  final ValueChanged<MyFamily>? onFamilyChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final graph = ref.watch(graphProvider(family.id));
    return graph.when(
      data: (g) => g.people.isEmpty
          ? _EmptyTree(family: family, graph: g)
          : _TreeCanvas(
              family: family,
              graph: g,
              onFamilyChanged: onFamilyChanged,
              tourKeys: tourKeys,
              onReady: onReady,
              wideFrame: wideFrame,
              onShowDetails: onShowDetails,
            ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('$e', textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(onPressed: () => ref.invalidate(graphProvider(family.id)), child: Text(context.l10n.tryAgain)),
        ]),
      ),
    );
  }
}

/// A brand-new family: invite the user to add the first person (often themselves or the oldest ancestor).
class _EmptyTree extends StatelessWidget {
  const _EmptyTree({required this.family, required this.graph});

  final MyFamily family;
  final FamilyGraphData graph;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.account_tree_outlined, size: 56, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 12),
          Text(context.l10n.startYourTree, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            context.l10n.startYourTreeBody,
            textAlign: TextAlign.center,
            style: const TextStyle(color: IranColors.muted),
          ),
          const SizedBox(height: 20),
          if (family.canEditTree)
            FilledButton.icon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => PersonFormScreen(family: family, graph: graph),
              )),
              icon: const Icon(Icons.person_add_alt),
              label: Text(context.l10n.addFirstPerson),
            )
          else
            Text(context.l10n.askEditor, style: const TextStyle(color: IranColors.muted)),
        ]),
      ),
    );
  }
}

class _TreeCanvas extends ConsumerStatefulWidget {
  const _TreeCanvas({
    required this.family,
    required this.graph,
    this.onFamilyChanged,
    this.tourKeys,
    this.onReady,
    this.wideFrame = false,
    this.onShowDetails,
  });

  final bool wideFrame;
  final VoidCallback? onShowDetails;

  final MyFamily family;
  final TreeTourKeys? tourKeys;
  final VoidCallback? onReady;
  final ValueChanged<MyFamily>? onFamilyChanged;
  final FamilyGraphData graph;

  @override
  ConsumerState<_TreeCanvas> createState() => _TreeCanvasState();
}

class _TreeCanvasState extends ConsumerState<_TreeCanvas> {
  static const _panelWidth = 380.0;
  static const _wideBreakpoint = 900.0;

  static const _topBarHeight = 96.0;

  final _transform = TransformationController();
  late TreeLayout _layout;

  /// Who is on the tree (whole family, a household, a connection...), and the tree cut to it.
  TreeScope _scope = TreeScope.everyone;
  late FamilyGraphData _shown;
  Size _viewport = Size.zero;
  String? _selected;
  bool _didFit = false;

  // Search & filter.
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  TreeFilter _filter = TreeFilter.none;
  late Map<String, int> _rowOf;
  int _cursor = -1; // which match the ‹ › buttons are on

  @override
  void initState() {
    super.initState();
    _relayout();
    _searchFocus.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(covariant _TreeCanvas old) {
    super.didUpdateWidget(old);
    if (old.graph != widget.graph) _relayout();
  }

  void _relayout() {
    final cut = _scope.apply(widget.graph, me: widget.family.myPersonId);
    // A scope that no longer matches anyone (a person was deleted): back to the whole family.
    if (cut.people.isEmpty) _scope = TreeScope.everyone;
    _shown = cut.people.isEmpty ? widget.graph : cut;
    _layout = TreeLayout.compute(_shown);
    // Generation number = which row of the canvas a card sits on (1 = top).
    final rows = _layout.positions.values.map((o) => o.dy).toSet().toList()..sort();
    _rowOf = {for (final e in _layout.positions.entries) e.key: rows.indexOf(e.value.dy) + 1};
  }

  @override
  void dispose() {
    _transform.dispose();
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  /// The card the tour lights up: your own, or else the eldest person (top-left of the tree).
  String? get _tourCardId {
    final me = widget.family.myPersonId;
    if (me != null && _layout.positions.containsKey(me)) return me;
    String? best;
    for (final e in _layout.positions.entries) {
      final b = best == null ? null : _layout.positions[best]!;
      if (b == null || e.value.dy < b.dy || (e.value.dy == b.dy && e.value.dx < b.dx)) best = e.key;
    }
    return best;
  }

  /// Matching ids in reading order (top row first, left to right), or null when no filter is on.
  List<String>? get _matches {
    final set = _filter.apply(_shown, generationOf: (id) => _rowOf[id] ?? 0, me: widget.family.myPersonId);
    if (set == null) return null;
    final list = set.where(_layout.positions.containsKey).toList()
      ..sort((a, b) {
        final pa = _layout.positions[a]!, pb = _layout.positions[b]!;
        final byRow = pa.dy.compareTo(pb.dy);
        return byRow != 0 ? byRow : pa.dx.compareTo(pb.dx);
      });
    return list;
  }

  void _setFilter(TreeFilter f) {
    setState(() {
      _filter = f;
      _cursor = -1;
    });
    // Chips (not typing) jump straight to the first match so the change is visible.
    final m = _matches;
    if (!f.hasQuery && m != null && m.isNotEmpty) _step(1);
  }

  void _step(int delta) {
    final m = _matches;
    if (m == null || m.isEmpty) return;
    setState(() => _cursor = (_cursor + delta) % m.length);
    _centerOn(m[_cursor]);
  }

  void _clearFilter() {
    _search.clear();
    _searchFocus.unfocus();
    setState(() {
      _filter = TreeFilter.none;
      _cursor = -1;
    });
  }

  void _pickResult(String id) {
    _searchFocus.unfocus();
    final m = _matches;
    setState(() => _cursor = m?.indexOf(id) ?? -1);
    _select(id);
  }

  Future<void> _openFilters() async {
    final next = await showModalBottomSheet<TreeFilter>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _FilterSheet(
        initial: _filter,
        generations: _rowOf.values.fold<int>(0, math.max),
        hasMe: widget.family.myPersonId != null,
        countFor: (f) =>
            f.apply(_shown, generationOf: (id) => _rowOf[id] ?? 0, me: widget.family.myPersonId)?.length ??
            _shown.people.length,
      ),
    );
    if (next != null && mounted) _setFilter(next);
  }

  bool get _wide => _viewport.width >= _wideBreakpoint;

  Future<void> _openScope() async {
    final next = await showScopeSheet(context, graph: widget.graph, initial: _scope, me: widget.family.myPersonId);
    if (next != null && mounted) _setScope(next);
  }

  /// Show only the chosen people, laid out as their own tree, then fit it on screen.
  void _setScope(TreeScope next) {
    setState(() {
      _scope = next;
      _selected = null;
      _cursor = -1;
      _relayout();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fit();
    });
  }


  /// Width left for the tree when the side panel is open.
  double get _treeWidth => _wide && _selected != null ? _viewport.width - _panelWidth : _viewport.width;

  double get _scale => _transform.value.getMaxScaleOnAxis();

  /// Matrix for "scale by s, then move by (dx, dy)", written out so it works on every
  /// vector_math version.
  Matrix4 _matrix(double s, double dx, double dy) => Matrix4.identity()
    ..setEntry(0, 0, s)
    ..setEntry(1, 1, s)
    ..setEntry(0, 3, dx)
    ..setEntry(1, 3, dy);

  void _fit() {
    final size = _layout.size;
    final s = math.min(1.0, math.min(_treeWidth / size.width, (_viewport.height - 80) / size.height));
    final scale = s.clamp(0.2, 1.0);
    _transform.value = _matrix(
      scale,
      (_treeWidth - size.width * scale) / 2,
      (_viewport.height - size.height * scale) / 2,
    );
  }

  void _centerOn(String id) {
    final scale = math.max(_scale, 0.9);
    final c = _layout.center(id);
    // On phones the bottom sheet covers the lower half, so aim higher.
    final targetY = _wide ? _viewport.height / 2 : _viewport.height * 0.25;
    _transform.value = _matrix(scale, _treeWidth / 2 - c.dx * scale, targetY - c.dy * scale);
  }

  void _zoom(double factor) {
    final s = (_scale * factor).clamp(0.2, 2.5);
    final k = s / _scale;
    final m = _transform.value;
    final cx = _treeWidth / 2, cy = _viewport.height / 2;
    final tx = m.getTranslation();
    _transform.value = _matrix(s, cx - (cx - tx.x) * k, cy - (cy - tx.y) * k);
  }

  void _select(String id) {
    setState(() => _selected = id);
    // Wait one frame so _treeWidth reflects the opened panel before centring.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _centerOn(id);
    });
    if (!_wide) _openSheet(id);
  }

  Future<void> _openForm({Person? edit, Person? anchor, RelativeType? relative}) async {
    final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(
      builder: (_) => PersonFormScreen(
        family: widget.family,
        graph: widget.graph,
        person: edit,
        anchor: anchor,
        relative: relative,
      ),
    ));
    if (saved == true && mounted && edit != null) setState(() => _selected = edit.id);
  }

  /// "This is me": link the logged-in account to this profile.
  Future<void> _claim(Person person) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(d.l10n.areYou(person.displayName)),
        content: Text(d.l10n.claimBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(d).pop(false), child: Text(d.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.of(d).pop(true), child: Text(d.l10n.yesThisIsMe)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final linkedText = context.l10n.linkedAs(person.displayName);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(apiProvider).claimPerson(widget.family.id, person.id);
      ref.invalidate(myFamiliesProvider);
      widget.onFamilyChanged?.call(widget.family.withMyPerson(person.id));
      messenger.showSnackBar(SnackBar(content: Text(linkedText)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  VoidCallback? _claimAction(Person p) => widget.family.myPersonId == null ? () => _claim(p) : null;

  VoidCallback? _inviteAction(Person p) => widget.family.canManage && p.id != widget.family.myPersonId
      ? () => showInviteSheet(context, family: widget.family, forPerson: p)
      : null;

  Future<void> _openSheet(String id) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.55,
        minChildSize: 0.3,
        maxChildSize: 0.92,
        builder: (ctx, scroll) => PersonDetails(
          family: widget.family,
          graph: widget.graph,
          person: widget.graph.byId[id]!,
          scrollController: scroll,
          onSelect: (other) {
            Navigator.of(ctx).pop();
            _select(other);
          },
          onEdit: widget.family.canEditTree
              ? () {
                  Navigator.of(ctx).pop();
                  _openForm(edit: widget.graph.byId[id]);
                }
              : null,
          onAddRelative: widget.family.canEditTree
              ? (type) {
                  Navigator.of(ctx).pop();
                  _openForm(anchor: widget.graph.byId[id], relative: type);
                }
              : null,
          onThisIsMe: widget.family.myPersonId == null
              ? () {
                  Navigator.of(ctx).pop();
                  _claim(widget.graph.byId[id]!);
                }
              : null,
          onInvite: _inviteAction(widget.graph.byId[id]!) == null
              ? null
              : () {
                  Navigator.of(ctx).pop();
                  showInviteSheet(context, family: widget.family, forPerson: widget.graph.byId[id]);
                },
        ),
      ),
    );
    // Only clear if the user didn't jump to another person from inside the sheet.
    if (mounted && !_wide && _selected == id) setState(() => _selected = null);
  }

  @override
  Widget build(BuildContext context) {
    final g = _shown; // the people on the tree now (everyone, or the chosen scope)
    final full = widget.graph; // details and relatives always use the whole family
    final me = widget.family.myPersonId;
    final matches = _matches;
    final matchSet = matches?.toSet();
    final current = matches != null && _cursor >= 0 && _cursor < matches.length ? matches[_cursor] : null;
    final tourCard = widget.tourKeys == null ? null : _tourCardId; // once per build, not per card
    final dark = Theme.of(context).brightness == Brightness.dark;
    final frame = widget.wideFrame;

    return LayoutBuilder(builder: (context, constraints) {
      final topBar = frame ? _topBarHeight : 0.0;
      _viewport = Size(constraints.maxWidth, constraints.maxHeight - topBar);
      if (!_didFit) {
        _didFit = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _fit();
          widget.onReady?.call();
        });
      }

      final search = _SearchPanel(
        key: widget.tourKeys?.search,
        controller: _search,
        focus: _searchFocus,
        filter: _filter,
        graph: g,
        matches: matches,
        cursor: _cursor,
        me: me,
        pill: frame,
        onQuery: (q) => setState(() {
          _filter = _filter.copyWith(query: q);
          _cursor = -1;
        }),
        onPick: _pickResult,
        onStep: _step,
        onFilters: _openFilters,
        onClear: _clearFilter,
        // Phones: the "who's on the tree" button sits in the search box; wide: in the top bar.
        onScope: frame ? null : _openScope,
        scopeActive: !_scope.isEveryone,
      );

      final canvas = Stack(
        children: [
          Positioned.fill(
            child: ColoredBox(
              color: dark ? TreeColors.canvasDark : TreeColors.canvas,
              child: InteractiveViewer(
                key: widget.tourKeys?.canvas,
                transformationController: _transform,
                constrained: false, // the canvas can be bigger than the screen
                boundaryMargin: const EdgeInsets.all(double.infinity),
                minScale: 0.2,
                maxScale: 2.5,
                child: SizedBox(
                  width: _layout.size.width,
                  height: _layout.size.height,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      _TreeBackground(size: _layout.size, dark: dark),
                      Positioned.fill(child: CustomPaint(painter: _LinesPainter(_layout))),
                      for (final pill in _layout.pills)
                        Positioned(
                          left: pill.center.dx - 60,
                          top: pill.center.dy - TreeLayout.pillHeight / 2,
                          width: 120,
                          height: TreeLayout.pillHeight,
                          child: _MarriagePill(order: pill.order),
                        ),
                      for (final p in g.people)
                        Positioned(
                          left: _layout.positions[p.id]!.dx,
                          top: _layout.positions[p.id]!.dy,
                          child: KeyedSubtree(
                            key: p.id == tourCard ? widget.tourKeys!.card : null,
                            child: PersonCard(
                              person: p,
                              isMe: p.id == me,
                              isSelected: p.id == _selected || p.id == current,
                              dimmed: matchSet != null && !matchSet.contains(p.id),
                              marriedIn: _layout.marriedIn.contains(p.id),
                              founder: _layout.founders.contains(p.id),
                              onTap: () => _select(p.id),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // What the lines mean: top-left on wide screens, a small foldable key on phones.
          if (frame)
            const PositionedDirectional(start: 16, top: 16, child: TreeLegend())
          else
            // Above the zoom bar, which spans most of a phone's width.
            const PositionedDirectional(end: 12, bottom: 76, child: TreeLegend(foldable: true)),
          if (!frame)
            Positioned(
              left: 12,
              right: 12,
              top: 12,
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 460), child: search),
              ),
            ),
          if (!_scope.isEveryone)
            Positioned(
              left: 0,
              right: 0,
              top: frame ? 16 : 76,
              child: Center(
                child: _ScopeBanner(
                  familyId: widget.family.id,
                  graph: full,
                  scope: _scope,
                  me: me,
                  count: g.people.length,
                  onEdit: _openScope,
                  onClear: () => _setScope(TreeScope.everyone),
                ),
              ),
            ),
          PositionedDirectional(
            start: 16,
            bottom: 16,
            child: _Controls(
              key: widget.tourKeys?.controls,
              onZoomIn: () => _zoom(1.25),
              onZoomOut: () => _zoom(0.8),
              onFit: _fit,
              onPrint: () => showPrintTree(context,
                  family: widget.family, graph: widget.graph, scope: _scope, me: widget.family.myPersonId),
              onMe: me == null || !g.byId.containsKey(me) ? null : () => _select(me),
            ),
          ),
        ],
      );

      // Wide screens: the top bar over the canvas; the search box floats over the bar so its
      // suggestions can drop down over the tree.
      // Title gets up to 300 px, the search box the rest (up to 680), the buttons [endWidth].
      final room = constraints.maxWidth - 28 - 52 - 16 - 16 - 16 - _TreeTopBar.endWidth;
      final titleWidth = (room * 0.38).clamp(160.0, 300.0);
      final searchLeft = 28 + 52 + 16 + titleWidth + 16;
      final searchWidth = (room - titleWidth).clamp(220.0, 680.0);
      final area = !frame
          ? canvas
          : Stack(children: [
              Positioned.fill(top: topBar, child: canvas),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: topBar,
                child: _TreeTopBar(
                  family: widget.family,
                  graph: full,
                  scope: _scope,
                  onScope: _openScope,
                  onShowDetails: widget.onShowDetails,
                  titleWidth: titleWidth,
                  searchWidth: searchWidth,
                ),
              ),
              PositionedDirectional(start: searchLeft, top: 24, width: searchWidth, child: search),
            ]);

      if (!_wide || _selected == null || full.byId[_selected] == null) return area;

      return Row(children: [
        Expanded(child: area),
        Container(
          width: _panelWidth,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: BorderDirectional(start: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
          ),
          child: PersonDetails(
            family: widget.family,
            graph: full,
            person: full.byId[_selected]!,
            onSelect: (id) => g.byId.containsKey(id) ? _select(id) : setState(() => _selected = id),
            onEdit: widget.family.canEditTree ? () => _openForm(edit: full.byId[_selected]) : null,
            onAddRelative: widget.family.canEditTree
                ? (type) => _openForm(anchor: full.byId[_selected], relative: type)
                : null,
            onThisIsMe: _claimAction(full.byId[_selected]!),
            onInvite: _inviteAction(full.byId[_selected]!),
            onClose: () => setState(() => _selected = null),
          ),
        ),
      ]);
    });
  }
}

/// The tree picture behind the cards (TREE_REDESIGN.md section 3): as tall as the tree, up to
/// 1.9 × as wide as tall, centred, faint. Multiplying the picture with the flat canvas colour
/// and drawing it at 26 % gives the same result as a multiply blend at 26 % over the canvas.
class _TreeBackground extends StatelessWidget {
  const _TreeBackground({required this.size, required this.dark});

  final Size size;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final h = size.height;
    final w = math.max(0.0, math.min(size.width - 80, h * 1.9));
    return Positioned(
      left: (size.width - w) / 2,
      top: 0,
      width: w,
      height: h,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: Opacity(
            opacity: dark ? 0.12 : 0.26,
            child: Image.asset(
              'assets/tree/tree_background.png',
              fit: BoxFit.fill,
              color: dark ? null : TreeColors.canvas,
              colorBlendMode: dark ? null : BlendMode.multiply,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ),
      ),
    );
  }
}

/// "1st marriage" over a founder's wife (or husband), on the marriage's colour.
class _MarriagePill extends StatelessWidget {
  const _MarriagePill({required this.order});

  final int order;

  static String label(BuildContext context, int order) => switch (order) {
        1 => context.l10n.legend1st,
        2 => context.l10n.legend2nd,
        3 => context.l10n.legend3rd,
        4 => context.l10n.legend4th,
        _ => context.l10n.legendNth(order),
      };

  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(color: TreeColors.marriage(order), borderRadius: BorderRadius.circular(10)),
          child: Text(label(context, order),
              maxLines: 1,
              style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600)),
        ),
      );
}

/// Over the tree when it shows part of the family: what it shows, how many, edit or show all.
/// For two people, the relationship word too ("Dayo is Deji's cousin").
class _ScopeBanner extends ConsumerWidget {
  const _ScopeBanner({
    required this.familyId,
    required this.graph,
    required this.scope,
    required this.me,
    required this.count,
    required this.onEdit,
    required this.onClear,
  });

  final String familyId;
  final FamilyGraphData graph;
  final TreeScope scope;
  final String? me;
  final int count;
  final VoidCallback onEdit;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pair = scope.kind == ScopeKind.connection && scope.people.length == 2 ? scope.people.toList() : null;
    return Material(
      color: Theme.of(context).colorScheme.surface,
      elevation: 3,
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 4, 6),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.filter_center_focus, size: 18, color: TreeColors.indigo),
          const SizedBox(width: 8),
          Flexible(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(ScopePicker.describe(context, graph, scope, me: me),
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
              if (pair != null)
                FutureBuilder<Kinship>(
                  future: ref.read(apiProvider).kinship(familyId, pair[0], pair[1]),
                  builder: (context, snap) {
                    final k = snap.data;
                    if (k == null || !k.related) return Text(context.l10n.scopeShowing(count),
                        style: const TextStyle(fontSize: 12, color: IranColors.muted));
                    return Text(
                      context.l10n.scopeKinship(
                          graph.byId[pair[0]]?.displayName ?? '', graph.byId[pair[1]]?.displayName ?? '', k.label),
                      maxLines: 2,
                      style: const TextStyle(fontSize: 12, color: IranColors.muted),
                    );
                  },
                )
              else
                Text(context.l10n.scopeShowing(count), style: const TextStyle(fontSize: 12, color: IranColors.muted)),
            ]),
          ),
          IconButton(tooltip: context.l10n.scopeButton, onPressed: onEdit, icon: const Icon(Icons.edit_outlined, size: 20)),
          IconButton(tooltip: context.l10n.scopeShowAll, onPressed: onClear, icon: const Icon(Icons.close, size: 20)),
        ]),
      ),
    );
  }
}

/// Wide screens: the family's logo, name and numbers, then (over it) the search box, then
/// "who's on the tree", language, ⓘ and the user's initials.
class _TreeTopBar extends ConsumerWidget {
  const _TreeTopBar({
    required this.family,
    required this.graph,
    required this.scope,
    required this.onScope,
    required this.onShowDetails,
    required this.titleWidth,
    required this.searchWidth,
  });

  final double titleWidth;

  final MyFamily family;
  final FamilyGraphData graph;
  final TreeScope scope;
  final VoidCallback onScope;
  final VoidCallback? onShowDetails;
  final double searchWidth;

  /// Room kept on the right for the scope, language, ⓘ and avatar buttons.
  static const endWidth = 330.0;

  /// "Ogunleye family" → "Ogunleye", so the title doesn't read "Ogunleye family family tree".
  static String shortName(String name) {
    final cut = name.replaceFirst(RegExp(r'\s+(family|famille|عائلة)$', caseSensitive: false), '').trim();
    return cut.isEmpty ? name : cut;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).valueOrNull;
    final locale = ref.watch(localeProvider);
    final language = appLanguages.where((l) => l.code == (locale?.languageCode ?? Localizations.localeOf(context).languageCode));
    final generations = graph.generations;
    final subtitle = [
      if (family.originLocation != null) family.originLocation!,
      context.l10n.treeGenerationCount(generations),
      context.l10n.treePeopleCount(graph.people.length),
    ].join(' · ');
    final outline = Theme.of(context).brightness == Brightness.dark
        ? Theme.of(context).colorScheme.outlineVariant
        : TreeColors.searchBorder;
    final initials = (user?.displayName ?? '?')
        .split(' ')
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();

    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 28),
      child: Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: FamilyLogo(url: family.logoUrl, size: 52),
        ),
        const SizedBox(width: 16),
        SizedBox(
          width: titleWidth,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(context.l10n.familyTreeTitle(shortName(family.name)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(subtitle,
                maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, color: TreeColors.dates)),
          ]),
        ),
        const SizedBox(width: 16),
        SizedBox(width: searchWidth), // the search box is drawn over this space
        const Spacer(),
        Badge(
          isLabelVisible: !scope.isEveryone,
          smallSize: 9,
          backgroundColor: TreeColors.gold,
          child: IconButton.outlined(
            tooltip: '${context.l10n.scopeButton}: ${ScopePicker.describe(context, graph, scope, me: family.myPersonId)}',
            onPressed: onScope,
            style: IconButton.styleFrom(minimumSize: const Size(48, 48), side: BorderSide(color: outline)),
            icon: const Icon(Icons.filter_center_focus),
          ),
        ),
        const SizedBox(width: 8),
        PopupMenuButton<String>(
          tooltip: context.l10n.language,
          onSelected: (code) => ref.read(localeProvider.notifier).set(code),
          itemBuilder: (_) => [for (final l in appLanguages) PopupMenuItem(value: l.code, child: Text(l.name))],
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: outline),
              color: Theme.of(context).colorScheme.surface,
            ),
            alignment: Alignment.center,
            child: Text('${language.isEmpty ? 'English' : language.first.name} ▾',
                style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
        ),
        const SizedBox(width: 8),
        IconButton.outlined(
          tooltip: context.l10n.familyDetails,
          onPressed: onShowDetails,
          style: IconButton.styleFrom(minimumSize: const Size(48, 48), side: BorderSide(color: outline)),
          icon: const Icon(Icons.info_outline),
        ),
        const SizedBox(width: 8),
        Tooltip(
          message: user?.displayName ?? '',
          child: CircleAvatar(
            radius: 24,
            backgroundColor: TreeColors.indigo,
            child: Text(initials, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ),
      ]),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({super.key, required this.onZoomIn, required this.onZoomOut, required this.onFit, required this.onPrint, this.onMe});

  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onFit;
  final VoidCallback onPrint;
  final VoidCallback? onMe;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      elevation: 2,
      borderRadius: BorderRadius.circular(12),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton(tooltip: context.l10n.zoomOut, onPressed: onZoomOut, icon: const Icon(Icons.remove)),
        IconButton(tooltip: context.l10n.zoomIn, onPressed: onZoomIn, icon: const Icon(Icons.add)),
        IconButton(tooltip: context.l10n.fitTree, onPressed: onFit, icon: const Icon(Icons.fit_screen_outlined)),
        IconButton(tooltip: context.l10n.printPdf, onPressed: onPrint, icon: const Icon(Icons.print_outlined)),
        if (onMe != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 6),
            child: FilledButton.icon(
              onPressed: onMe,
              icon: const Icon(Icons.my_location, size: 18),
              label: Text(context.l10n.me),
            ),
          ),
      ]),
    );
  }
}

/// Draws the lines behind the cards (TREE_REDESIGN.md section 5):
///  - marriages 3 px in the colour of their order (1st blue, 2nd green, 3rd orange, 4th purple,
///    an only marriage gold), dashed when divorced or separated;
///  - parent → children 1.5 px brown-grey; adoption or fostering 2 px dashed indigo.
class _LinesPainter extends CustomPainter {
  _LinesPainter(this.layout);

  final TreeLayout layout;

  @override
  void paint(Canvas canvas, Size size) {
    final connector = Paint()
      ..color = TreeColors.connector
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    for (final line in layout.connectors) {
      _draw(canvas, line, connector);
    }
    final raised = Paint()
      ..color = TreeColors.raised
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    for (final line in layout.raisedLinks) {
      _draw(canvas, line, raised);
    }
    for (final line in layout.marriages) {
      _draw(
        canvas,
        line,
        Paint()
          ..color = TreeColors.marriage(line.order)
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  static void _draw(Canvas canvas, TreeLine line, Paint paint) {
    final path = Path()..moveTo(line.points.first.dx, line.points.first.dy);
    for (final p in line.points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(line.dashed ? _dashed(path, 8, 6) : path, paint);
  }

  static Path _dashed(Path source, double dash, double gap) {
    final out = Path();
    for (final metric in source.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        out.addPath(metric.extractPath(d, math.min(d + dash, metric.length)), Offset.zero);
        d += dash + gap;
      }
    }
    return out;
  }

  @override
  bool shouldRepaint(_LinesPainter old) => old.layout != layout;
}

/// What the lines mean (TREE_REDESIGN.md section 6). On phones it folds into a small button.
class TreeLegend extends StatefulWidget {
  const TreeLegend({super.key, this.foldable = false});

  final bool foldable;

  @override
  State<TreeLegend> createState() => _TreeLegendState();
}

class _TreeLegendState extends State<TreeLegend> {
  late bool _open = !widget.foldable;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).brightness == Brightness.dark ? Colors.white70 : const Color(0xFF3A3842);
    Widget row(Widget sample, String label) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(width: 20, child: Center(child: sample)),
            const SizedBox(width: 9),
            Text(label, style: TextStyle(fontSize: 12.5, color: text)),
          ]),
        );
    Widget line(Color c, {bool dashed = false, double width = 3}) =>
        CustomPaint(size: const Size(18, 4), painter: _LineSample(c, dashed: dashed, width: width));

    if (!_open) {
      return Material(
        color: Theme.of(context).colorScheme.surface,
        elevation: 2,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => setState(() => _open = true),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              for (final c in [...TreeColors.marriages.take(3), TreeColors.onlyMarriage])
                Padding(padding: const EdgeInsetsDirectional.only(end: 3), child: line(c)),
              const SizedBox(width: 6),
              Text(l.legendShow, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
            ]),
          ),
        ),
      );
    }

    return Material(
      color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.95),
      elevation: widget.foldable ? 2 : 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
            color: Theme.of(context).brightness == Brightness.dark
                ? TreeColors.cardBorderDark
                : TreeColors.cardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Row(mainAxisSize: MainAxisSize.min, children: [
            Text(l.legendTitle, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            if (widget.foldable) ...[
              const SizedBox(width: 24),
              InkWell(
                onTap: () => setState(() => _open = false),
                child: const Icon(Icons.close, size: 16),
              ),
            ],
          ]),
          row(line(TreeColors.marriages[0]), l.legend1st),
          row(line(TreeColors.marriages[1]), l.legend2nd),
          row(line(TreeColors.marriages[2]), l.legend3rd),
          row(line(TreeColors.marriages[3]), l.legend4th),
          row(line(TreeColors.onlyMarriage), l.legendOnly),
          row(line(TreeColors.connector, dashed: true), l.legendDivorced),
          row(line(TreeColors.raised, dashed: true, width: 2), l.legendRaised),
          row(PassedOnCross(color: text, size: 12), l.legendPassedOn),
        ]),
      ),
    );
  }
}

class _LineSample extends CustomPainter {
  _LineSample(this.color, {this.dashed = false, this.width = 3});

  final Color color;
  final bool dashed;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = width;
    final y = size.height / 2;
    if (!dashed) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      return;
    }
    for (var x = 0.0; x < size.width; x += 8) {
      canvas.drawLine(Offset(x, y), Offset(math.min(x + 5, size.width), y), paint);
    }
  }

  @override
  bool shouldRepaint(_LineSample old) => old.color != color || old.dashed != dashed;
}

/// The search box over the tree: suggestions while typing, then "3 of 7 ‹ ›" to hop between matches.
class _SearchPanel extends StatelessWidget {
  const _SearchPanel({
    super.key,
    required this.controller,
    required this.focus,
    required this.filter,
    required this.graph,
    required this.matches,
    required this.cursor,
    required this.me,
    required this.onQuery,
    required this.onPick,
    required this.onStep,
    required this.onFilters,
    required this.onClear,
    this.onScope,
    this.scopeActive = false,
    this.pill = false,
  });

  /// Phones: "who's on the tree" button inside the search box.
  final VoidCallback? onScope;
  final bool scopeActive;

  /// Wide screens: the white pill of the top bar, with the filter button in a round chip.
  final bool pill;

  final TextEditingController controller;
  final FocusNode focus;
  final TreeFilter filter;
  final FamilyGraphData graph;
  final List<String>? matches;
  final int cursor;
  final String? me;
  final ValueChanged<String> onQuery;
  final ValueChanged<String> onPick;
  final ValueChanged<int> onStep;
  final VoidCallback onFilters;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final m = matches;

    // TextFieldTapRegion: tapping a suggestion counts as "inside" the search box, so on web
    // and desktop the field doesn't lose focus (and hide the list) before the tap lands.
    final dark = Theme.of(context).brightness == Brightness.dark;
    return TextFieldTapRegion(
      child: Material(
      color: scheme.surface,
      elevation: pill ? 2 : 3,
      shadowColor: pill ? const Color(0x22281E0A) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(pill ? 24 : 14),
        side: pill ? BorderSide(color: dark ? scheme.outlineVariant : TreeColors.searchBorder) : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const SizedBox(width: 12),
          const Icon(Icons.search, color: IranColors.muted),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focus,
              onChanged: onQuery,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) {
                if (m != null && m.isNotEmpty) onPick(m.first);
              },
              decoration: InputDecoration(
                hintText: context.l10n.searchHint,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
              ),
            ),
          ),
          if (filter.isActive)
            IconButton(tooltip: context.l10n.clearSearch, onPressed: onClear, icon: const Icon(Icons.close)),
          if (onScope != null)
            Badge(
              isLabelVisible: scopeActive,
              smallSize: 8,
              backgroundColor: IranColors.ochre,
              child: IconButton(
                  tooltip: context.l10n.scopeButton,
                  onPressed: onScope,
                  icon: const Icon(Icons.filter_center_focus)),
            ),
          Badge(
            isLabelVisible: filter.chipCount > 0,
            label: Text('${filter.chipCount}'),
            backgroundColor: IranColors.ochre,
            textColor: IranColors.ink,
            child: pill
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: IconButton(
                      tooltip: context.l10n.filters,
                      onPressed: onFilters,
                      style: IconButton.styleFrom(
                        backgroundColor: dark ? scheme.surfaceContainerHighest : TreeColors.filterButton,
                        fixedSize: const Size(40, 40),
                        minimumSize: const Size(40, 40),
                      ),
                      icon: Icon(Icons.tune, size: 18, color: dark ? null : TreeColors.indigo),
                    ),
                  )
                : IconButton(tooltip: context.l10n.filters, onPressed: onFilters, icon: const Icon(Icons.tune)),
          ),
          SizedBox(width: pill ? 6 : 4),
        ]),
        if (focus.hasFocus && filter.hasQuery && m != null) ...[
          const Divider(height: 1),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 320),
            child: m.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(context.l10n.noOneMatchesHint,
                        style: const TextStyle(color: IranColors.muted)),
                  )
                : ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    children: [
                      for (final id in m.take(20))
                        _ResultTile(
                          person: graph.byId[id]!,
                          detail: TreeFilter.matchedDetail(graph.byId[id]!, filter.query),
                          isMe: id == me,
                          onTap: () => onPick(id),
                        ),
                      if (m.length > 20)
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text('${m.length - 20} more: keep typing to narrow it down',
                              style: const TextStyle(color: IranColors.muted, fontSize: 12)),
                        ),
                    ],
                  ),
          ),
        ] else if (m != null) ...[
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 2, 4, 2),
            child: Row(children: [
              Expanded(
                child: Text(
                  m.isEmpty
                      ? context.l10n.noMatches
                      : cursor >= 0
                          ? context.l10n.matchCursor(cursor + 1, m.length)
                          : context.l10n.xOfPeople(m.length, graph.people.length),
                  style: const TextStyle(fontSize: 13, color: IranColors.muted, fontWeight: FontWeight.w600),
                ),
              ),
              IconButton(
                  tooltip: context.l10n.previousMatch,
                  onPressed: m.isEmpty ? null : () => onStep(-1),
                  icon: const Icon(Icons.chevron_left)),
              IconButton(
                  tooltip: context.l10n.nextMatch,
                  onPressed: m.isEmpty ? null : () => onStep(1),
                  icon: const Icon(Icons.chevron_right)),
            ]),
          ),
        ],
      ]),
    ),
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.person, required this.detail, required this.isMe, required this.onTap});

  final Person person;
  final String? detail;
  final bool isMe;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final sub = [if (person.years.isNotEmpty) person.years, if (detail != null) detail!].join(' · ');
    return ListTile(
      dense: true,
      leading: PersonAvatar(person: person, radius: 17),
      title: Text(isMe ? '${person.displayName} (you)' : person.displayName,
          maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: sub.isEmpty ? null : Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis),
      onTap: onTap,
    );
  }
}

/// Chips for living/deceased, gender, generation and "my direct line", with a live count.
class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.initial, required this.generations, required this.hasMe, required this.countFor});

  final TreeFilter initial;
  final int generations;
  final bool hasMe;
  final int Function(TreeFilter) countFor;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late TreeFilter f = widget.initial;

  @override
  Widget build(BuildContext context) {
    Widget section(String title, List<Widget> chips) => Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: chips),
          ]),
        );
    ChoiceChip chip(String label, bool on, VoidCallback tap) =>
        ChoiceChip(label: Text(label), selected: on, onSelected: (_) => setState(tap));

    final count = widget.countFor(f);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Text(context.l10n.filterTree, style: Theme.of(context).textTheme.titleLarge),
            const Spacer(),
            if (f.chipCount > 0) TextButton(onPressed: () => setState(() => f = f.clearChips()), child: Text(context.l10n.reset)),
          ]),
          const SizedBox(height: 12),
          section(context.l10n.status, [
            chip(context.l10n.everyone, f.status == LifeStatus.all, () => f = f.copyWith(status: LifeStatus.all)),
            chip(context.l10n.living, f.status == LifeStatus.living, () => f = f.copyWith(status: LifeStatus.living)),
            chip(context.l10n.deceased, f.status == LifeStatus.deceased, () => f = f.copyWith(status: LifeStatus.deceased)),
          ]),
          section(context.l10n.gender, [
            chip(context.l10n.all, f.gender == GenderFilter.all, () => f = f.copyWith(gender: GenderFilter.all)),
            chip(context.l10n.male, f.gender == GenderFilter.male, () => f = f.copyWith(gender: GenderFilter.male)),
            chip(context.l10n.female, f.gender == GenderFilter.female, () => f = f.copyWith(gender: GenderFilter.female)),
          ]),
          if (widget.generations > 1)
            section(context.l10n.generation, [
              chip(context.l10n.all, f.generation == null, () => f = f.copyWith(generation: () => null)),
              for (var gen = 1; gen <= widget.generations; gen++)
                chip(_genLabel(context, gen), f.generation == gen, () => f = f.copyWith(generation: () => gen)),
            ]),
          if (widget.hasMe)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.l10n.myLineOnly),
              subtitle: Text(context.l10n.myLineOnlySubtitle),
              value: f.myLineOnly,
              onChanged: (v) => setState(() => f = f.copyWith(myLineOnly: v)),
            ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(f),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            child: Text(count == 0 ? context.l10n.noOneMatches : context.l10n.showPeople(count)),
          ),
        ]),
      ),
    );
  }

  static String _genLabel(BuildContext context, int g) {
    if (g == 1) return context.l10n.genEldest;
    if (context.l10n.localeName == 'en') return switch (g) { 2 => '2nd', 3 => '3rd', _ => '${g}th' };
    return context.l10n.genN(g);
  }
}
