import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'event_form_screen.dart';
import 'event_screen.dart';
import '../../l10n/l10n.dart';

/// The family calendar as an agenda: the next 12 months, grouped by month.
/// Birthdays, anniversaries and remembrance days come from the tree; events are added by members.
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key, required this.family});

  final MyFamily family;

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  /// null = everything; otherwise one CalendarItem.kind.
  String? _kind;

  List<(String?, String)> _filters(BuildContext context) => [
        (null, context.l10n.all),
        ('EVENT', context.l10n.calEvents),
        ('BIRTHDAY', context.l10n.calBirthdays),
        ('WEDDING_ANNIVERSARY', context.l10n.calAnniversaries),
        ('REMEMBRANCE', context.l10n.calRemembrance),
      ];

  Future<void> _addEvent() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => EventFormScreen(family: widget.family)),
    );
    if (saved == true) ref.invalidate(calendarProvider(widget.family.id));
  }

  Future<void> _open(CalendarItem item) async {
    if (item.isEvent && item.eventId != null) {
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => EventScreen(family: widget.family, eventId: item.eventId!),
      ));
      ref.invalidate(calendarProvider(widget.family.id)); // RSVP or edits may have changed
      return;
    }
    // Birthdays etc.: a small sheet with who it's about.
    final graph = ref.read(graphProvider(widget.family.id)).valueOrNull;
    final names = item.personIds.map((id) => graph?.byId[id]?.fullName).whereType<String>().toList();
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              _KindIcon(item: item, size: 48),
              const SizedBox(width: 14),
              Expanded(child: Text(item.title, style: Theme.of(sheet).textTheme.titleLarge)),
            ]),
            const SizedBox(height: 12),
            Text('${_longDate(item.localDay)} · ${_relative(context, item.localDay)}',
                style: const TextStyle(color: IranColors.muted)),
            if (item.subtitle != null) ...[const SizedBox(height: 6), Text(item.subtitle!)],
            if (names.isNotEmpty) ...[const SizedBox(height: 12), Text(names.join(' & '))],
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final calendar = ref.watch(calendarProvider(widget.family.id));

    return Scaffold(
      floatingActionButton: widget.family.canAddMemories
          ? FloatingActionButton.extended(onPressed: _addEvent, icon: const Icon(Icons.event), label: Text(context.l10n.addEvent))
          : null,
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(calendarProvider(widget.family.id).future),
        child: calendar.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(children: [
            Padding(padding: const EdgeInsets.all(32), child: Text('$e', textAlign: TextAlign.center)),
            Center(
              child: FilledButton(
                onPressed: () => ref.invalidate(calendarProvider(widget.family.id)),
                child: Text(context.l10n.tryAgain),
              ),
            ),
          ]),
          data: (all) {
            final items = _kind == null ? all : all.where((i) => i.kind == _kind).toList();
            // Group by month, keeping order.
            final months = <String, List<CalendarItem>>{};
            for (final i in items) {
              (months[_monthLabel(i.localDay)] ??= []).add(i);
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    for (final (kind, label) in _filters(context))
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          label: Text(label),
                          selected: _kind == kind,
                          onSelected: (_) => setState(() => _kind = kind),
                        ),
                      ),
                  ]),
                ),
                if (items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(40),
                    child: Text(
                      context.l10n.calendarEmpty,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: IranColors.muted),
                    ),
                  ),
                for (final entry in months.entries) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 20, bottom: 8),
                    child: Text(entry.key,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                  ),
                  for (final item in entry.value) _ItemTile(item: item, onTap: () => _open(item)),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.item, required this.onTap});

  final CalendarItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final day = item.localDay;
    final soon = day.difference(_today()).inDays <= 7;
    final time = item.isEvent && !item.allDay && item.startsAt != null
        ? MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(item.startsAt!.toLocal()))
        : null;
    final details = [
      if (time != null) time,
      if (item.isEvent) item.location else item.subtitle,
      if (item.isEvent && (item.goingCount ?? 0) > 0) context.l10n.nGoing(item.goingCount!),
    ].whereType<String>().join(' · ');

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: SizedBox(
          width: 48,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(_weekday(day), style: const TextStyle(fontSize: 11, color: IranColors.muted)),
            Text('${day.day}',
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w800, color: soon ? IranColors.ochreText : Theme.of(context).colorScheme.primary)),
          ]),
        ),
        title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(details.isEmpty ? _relative(context, day) : '$details\n${_relative(context, day)}'),
        isThreeLine: details.isNotEmpty,
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          if (item.myStatus == 'GOING') const Icon(Icons.check_circle, color: Colors.green, size: 20),
          const SizedBox(width: 6),
          _KindIcon(item: item),
        ]),
      ),
    );
  }
}

class _KindIcon extends StatelessWidget {
  const _KindIcon({required this.item, this.size = 36});

  final CalendarItem item;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (item.kind) {
      'BIRTHDAY' => (Icons.cake_outlined, IranColors.ochreText),
      'WEDDING_ANNIVERSARY' => (Icons.favorite_outline, const Color(0xFFB4436C)),
      'REMEMBRANCE' => (Icons.local_florist_outlined, IranColors.deceased),
      _ => (Icons.event_outlined, Theme.of(context).colorScheme.primary),
    };
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: color.withValues(alpha: 0.12),
      child: Icon(icon, color: color, size: size * 0.55),
    );
  }
}

// ---------- date words ----------

DateTime _today() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

/// Month and day names come from intl in the app's language (Intl.defaultLocale).
String _monthLabel(DateTime d) =>
    d.year == DateTime.now().year ? DateFormat.MMMM().format(d) : DateFormat.yMMMM().format(d);

String _longDate(DateTime d) => DateFormat('EEE d MMMM y').format(d);

/// "Mon", "lun.", "الاثنين": the short weekday in the app's language.
String _weekday(DateTime d) => DateFormat('EEE').format(d);

String _relative(BuildContext context, DateTime d) {
  final l = context.l10n;
  final days = d.difference(_today()).inDays;
  if (days == 0) return l.today;
  if (days == 1) return l.tomorrow;
  if (days < 0) return l.daysAgo(-days);
  if (days < 7) return l.inDays(days);
  if (days < 14) return l.nextWeek;
  return l.inWeeks((days / 7).round());
}
