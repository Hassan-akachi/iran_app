import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../calendar/calendar_screen.dart';
import '../memories/memories_screen.dart';
import '../tree/tree_screen.dart';
import 'families_screen.dart';
import 'family_form_screen.dart';
import 'family_logo.dart';
import '../../core/tour/spotlight_tour.dart';
import '../kinship/kinship_words_screen.dart';
import '../map/map_screen.dart';
import 'gedcom_screen.dart';
import 'invite_sheet.dart';
import '../book/legacy_book.dart';
import '../dues/dues_screen.dart';
import '../../l10n/l10n.dart';

/// Inside one family: the Tree, Memories and Calendar tabs, and the family's details.
class FamilyHomeScreen extends StatefulWidget {
  const FamilyHomeScreen({super.key, required this.family, this.initialTab = 0});

  final MyFamily family;

  /// 0 Tree, 1 Memories, 2 Calendar, 3 Map.
  final int initialTab;

  static const calendarTab = 2;

  @override
  State<FamilyHomeScreen> createState() => _FamilyHomeScreenState();
}

class _FamilyHomeScreenState extends State<FamilyHomeScreen> {
  late int _tab = widget.initialTab;
  late final Set<int> _visited = {widget.initialTab};
  late MyFamily _family = widget.family;

  Future<void> _showDetails() async {
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              FamilyLogo(url: _family.logoUrl, size: 64),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_family.name, style: Theme.of(sheet).textTheme.titleLarge),
                  if (_family.originLocation != null)
                    Text(_family.originLocation!, style: const TextStyle(color: IranColors.muted)),
                ]),
              ),
            ]),
            if (_family.motto != null) ...[
              const SizedBox(height: 16),
              Text('“${_family.motto}”',
                  style: TextStyle(fontStyle: FontStyle.italic, fontSize: 16, color: Theme.of(sheet).colorScheme.primary)),
            ],
            if (_family.description != null) ...[
              const SizedBox(height: 12),
              Text(_family.description!, style: const TextStyle(height: 1.45)),
            ],
            const SizedBox(height: 12),
            Text(sheet.l10n.yourRole(FamiliesScreen.roleLabelOf(sheet, _family.myRole)),
                style: const TextStyle(color: IranColors.muted)),
            if (_family.canManage) ...[
              const SizedBox(height: 16),
              Wrap(spacing: 8, runSpacing: 8, children: [
                FilledButton.icon(
                  onPressed: () => Navigator.of(sheet).pop('invite'),
                  icon: const Icon(Icons.person_add_alt),
                  label: Text(sheet.l10n.inviteRelative),
                ),
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(sheet).pop('edit'),
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(sheet.l10n.editFamilyDetails),
                ),
              ]),
            ],
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => Navigator.of(sheet).pop('dues'),
              icon: const Icon(Icons.savings_outlined),
              label: Text(sheet.l10n.familyDues),
            ),
            TextButton.icon(
              onPressed: () => Navigator.of(sheet).pop('book'),
              icon: const Icon(Icons.menu_book_outlined),
              label: Text(sheet.l10n.familyBookMenu),
            ),
            TextButton.icon(
              onPressed: () => Navigator.of(sheet).pop('words'),
              icon: const Icon(Icons.translate),
              label: Text(sheet.l10n.relationshipWordsMenu),
            ),
            if (_family.canEditTree) ...[
              TextButton.icon(
                onPressed: () => Navigator.of(sheet).pop('gedcom'),
                icon: const Icon(Icons.import_export),
                label: Text(sheet.l10n.gedcomMenu),
              ),
            ],
          ]),
        ),
      ),
    );
    if (!mounted) return;
    if (action == 'dues') {
      await Navigator.of(context).push(MaterialPageRoute(builder: (_) => DuesScreen(family: _family)));
      return;
    }
    if (action == 'book') {
      await showFamilyBook(context, _family);
      return;
    }
    if (action == 'words') {
      await Navigator.of(context).push(MaterialPageRoute(builder: (_) => KinshipWordsScreen(family: _family)));
      return;
    }
    if (action == 'gedcom') {
      await Navigator.of(context).push(MaterialPageRoute(builder: (_) => GedcomScreen(family: _family)));
      return;
    }
    if (action == 'invite') {
      await showInviteSheet(context, family: _family);
      return;
    }
    if (action != 'edit') return;
    final saved = await Navigator.of(context).push<MyFamily>(
      MaterialPageRoute(builder: (_) => FamilyFormScreen(family: _family)),
    );
    if (saved != null && mounted) setState(() => _family = saved);
  }

  // ---------------------------------------------------------------- first-run tour

  final _tourKeys = TreeTourKeys();
  final _infoKey = GlobalKey(debugLabel: 'tour-info');
  final _navKey = GlobalKey(debugLabel: 'tour-nav');
  bool _tourChecked = false;

  /// The tree is on screen: play the tour once per device (Settings → Replay the tour resets it).
  Future<void> _maybeTour() async {
    if (_tourChecked) return;
    _tourChecked = true;
    if (await TourMemory.seen(TourMemory.treeTour)) return;
    await Future<void>.delayed(const Duration(milliseconds: 700)); // let the fit animation settle
    if (!mounted || _tab != 0 || SpotlightTour.isShowing) return;
    final claimed = _family.myPersonId != null;
    SpotlightTour.show(context, [
      TourStep(
        target: _tourKeys.canvas,
        padding: -12,
        title: context.l10n.tourTreeTitle,
        body: context.l10n.tourTreeBody,
      ),
      TourStep(
        target: _tourKeys.card,
        title: claimed ? context.l10n.tourYouTitle : context.l10n.tourAnyoneTitle,
        body: claimed ? context.l10n.tourYouBody : context.l10n.tourAnyoneBody,
      ),
      TourStep(
        target: _tourKeys.search,
        title: context.l10n.tourSearchTitle,
        body: context.l10n.tourSearchBody,
      ),
      TourStep(
        target: _tourKeys.controls,
        title: context.l10n.tourControlsTitle,
        body: context.l10n.tourControlsBody,
      ),
      TourStep(
        target: _navKey,
        title: context.l10n.tourNavTitle,
        body: context.l10n.tourNavBody,
      ),
      TourStep(
        target: _infoKey,
        circle: true,
        title: context.l10n.tourInfoTitle,
        body: context.l10n.tourInfoBody,
      ),
    ], onDone: () => TourMemory.markSeen(TourMemory.treeTour));
  }

  static String _navLabel(BuildContext context, String key) => switch (key) {
        'Tree' => context.l10n.navTree,
        'Memories' => context.l10n.navMemories,
        'Calendar' => context.l10n.navCalendar,
        _ => context.l10n.navMap,
      };

  static const _destinations = [
    (Icons.account_tree_outlined, Icons.account_tree, 'Tree'),
    (Icons.photo_library_outlined, Icons.photo_library, 'Memories'),
    (Icons.calendar_month_outlined, Icons.calendar_month, 'Calendar'),
    (Icons.public_outlined, Icons.public, 'Map'),
  ];

  @override
  Widget build(BuildContext context) {
    // Wide screens (web, tablets, desktop): a side rail instead of a bottom bar, so the tree gets
    // the full height and the layout reads like a desktop app rather than a stretched phone.
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final pages = IndexedStack(
      // IndexedStack keeps every tab alive, so the tree keeps its zoom when you switch back.
      index: _tab,
      children: [
        TreeScreen(
          family: _family,
          tourKeys: _tourKeys,
          onReady: _maybeTour,
          onFamilyChanged: (f) => setState(() => _family = f),
        ),
        MemoriesScreen(family: _family),
        CalendarScreen(family: _family),
        // Built on first visit only: no map tiles are downloaded for people who never open it.
        _visited.contains(3) ? MapScreen(family: _family) : const SizedBox.shrink(),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          FamilyLogo(url: _family.logoUrl, size: 32),
          const SizedBox(width: 10),
          Flexible(child: Text(_family.name, overflow: TextOverflow.ellipsis)),
        ]),
        actions: [
          IconButton(
            key: _infoKey,
            tooltip: context.l10n.familyDetails,
            onPressed: _showDetails,
            icon: const Icon(Icons.info_outline),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: wide
          ? Row(children: [
              NavigationRail(
                key: _navKey,
                selectedIndex: _tab,
                onDestinationSelected: (i) => setState(() {
                _tab = i;
                _visited.add(i);
              }),
                labelType: NavigationRailLabelType.all,
                groupAlignment: -0.9,
                destinations: [
                  for (final (icon, selected, label) in _destinations)
                    NavigationRailDestination(icon: Icon(icon), selectedIcon: Icon(selected), label: Text(_navLabel(context, label))),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: pages),
            ])
          : pages,
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              key: _navKey,
              selectedIndex: _tab,
              onDestinationSelected: (i) => setState(() {
                _tab = i;
                _visited.add(i);
              }),
              destinations: [
                for (final (icon, selected, label) in _destinations)
                  NavigationDestination(icon: Icon(icon), selectedIcon: Icon(selected), label: _navLabel(context, label)),
              ],
            ),
    );
  }
}
