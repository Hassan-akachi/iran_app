import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/launch.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'event_form_screen.dart';
import '../../l10n/l10n.dart';

/// One event: when and where, who's coming, and your RSVP.
class EventScreen extends ConsumerStatefulWidget {
  const EventScreen({super.key, required this.family, required this.eventId});

  final MyFamily family;
  final String eventId;

  @override
  ConsumerState<EventScreen> createState() => _EventScreenState();
}

class _EventScreenState extends ConsumerState<EventScreen> {
  bool _busy = false;
  int? _guests; // local edit of "how many are you bringing"

  EventKey get _key => (familyId: widget.family.id, eventId: widget.eventId);

  Future<void> _answer(String status, int guests) async {
    setState(() => _busy = true);
    try {
      await ref.read(apiProvider).rsvp(widget.family.id, widget.eventId, status, guests);
      ref.invalidate(eventProvider(_key));
    } catch (e) {
      _snack('$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit(FamilyEventDetail e) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => EventFormScreen(family: widget.family, event: e)),
    );
    if (saved == true) ref.invalidate(eventProvider(_key));
  }

  Future<void> _delete(FamilyEventDetail e) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(d.l10n.deleteEventQ),
        content: Text(d.l10n.deleteEventBody(e.title)),
        actions: [
          TextButton(onPressed: () => Navigator.of(d).pop(false), child: Text(d.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.of(d).pop(true), child: Text(d.l10n.delete)),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(apiProvider).deleteEvent(widget.family.id, widget.eventId);
      if (mounted) Navigator.of(context).pop();
    } catch (err) {
      _snack('$err');
    }
  }

  void _snack(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  String _when(FamilyEventDetail e) {
    final loc = MaterialLocalizations.of(context);
    final date = loc.formatFullDate(e.day);
    if (e.allDay) return '$date · All day';
    final start = loc.formatTimeOfDay(TimeOfDay.fromDateTime(e.startsAt.toLocal()));
    final end = e.endsAt == null ? '' : ' – ${loc.formatTimeOfDay(TimeOfDay.fromDateTime(e.endsAt!.toLocal()))}';
    return '$date · $start$end';
  }

  @override
  Widget build(BuildContext context) {
    final event = ref.watch(eventProvider(_key));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.event),
        actions: [
          if (event.valueOrNull?.canEdit == true) ...[
            IconButton(tooltip: context.l10n.edit, onPressed: () => _edit(event.value!), icon: const Icon(Icons.edit_outlined)),
            IconButton(tooltip: context.l10n.delete, onPressed: () => _delete(event.value!), icon: const Icon(Icons.delete_outline)),
          ],
        ],
      ),
      body: event.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Padding(padding: const EdgeInsets.all(32), child: Text('$e'))),
        data: (e) {
          final guests = _guests ?? e.myGuests;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(eventTypeLabel(context, e.type).toUpperCase(),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: IranColors.ochreText)),
              const SizedBox(height: 6),
              Text(e.title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.schedule, color: Theme.of(context).colorScheme.primary),
                title: Text(_when(e)),
                subtitle: e.allDay ? null : Text(context.l10n.localTime),
              ),
              if (e.location != null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.place_outlined, color: Theme.of(context).colorScheme.primary),
                  title: Text(e.location!),
                  subtitle: Text(context.l10n.openInMaps),
                  onTap: () => Launch.map(context, e.location!),
                ),
              if (e.description != null) ...[
                const SizedBox(height: 8),
                Text(e.description!, style: const TextStyle(height: 1.45)),
              ],
              if (e.createdByName != null) ...[
                const SizedBox(height: 12),
                Text(context.l10n.addedBy(e.createdByName ?? ''), style: const TextStyle(fontSize: 12, color: IranColors.muted)),
              ],
              const Divider(height: 32),
              Text(context.l10n.areYouComing, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              SegmentedButton<String>(
                emptySelectionAllowed: true,
                segments: [
                  ButtonSegment(value: 'GOING', label: Text(context.l10n.going), icon: const Icon(Icons.check)),
                  ButtonSegment(value: 'MAYBE', label: Text(context.l10n.maybe), icon: const Icon(Icons.help_outline)),
                  ButtonSegment(value: 'NOT_GOING', label: Text(context.l10n.cantGo), icon: const Icon(Icons.close)),
                ],
                selected: {if (e.myStatus != null) e.myStatus!},
                onSelectionChanged: _busy
                    ? null
                    : (s) {
                        if (s.isNotEmpty) _answer(s.first, s.first == 'GOING' ? guests : 0);
                      },
              ),
              if (e.myStatus == 'GOING') ...[
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: Text(context.l10n.bringingOthers)),
                  IconButton(
                    tooltip: context.l10n.fewer,
                    onPressed: guests > 0 && !_busy ? () => setState(() => _guests = guests - 1) : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('$guests', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  IconButton(
                    tooltip: context.l10n.more,
                    onPressed: guests < 20 && !_busy ? () => setState(() => _guests = guests + 1) : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ]),
                if (guests != e.myGuests)
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton(
                      onPressed: _busy
                          ? null
                          : () async {
                              await _answer('GOING', guests);
                              if (mounted) setState(() => _guests = null);
                            },
                      child: Text(context.l10n.update),
                    ),
                  ),
              ],
              const Divider(height: 32),
              Text(context.l10n.rsvpCounts(e.goingCount, e.maybeCount, e.notGoingCount),
                  style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              for (final a in e.attendees)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    switch (a.status) {
                      'GOING' => Icons.check_circle,
                      'MAYBE' => Icons.help,
                      _ => Icons.cancel,
                    },
                    color: switch (a.status) {
                      'GOING' => Colors.green,
                      'MAYBE' => IranColors.ochreText,
                      _ => IranColors.muted,
                    },
                  ),
                  title: Text(a.displayName),
                  trailing: a.guests > 0 ? Text('+${a.guests}') : null,
                ),
            ],
          );
        },
      ),
    );
  }
}

/// An event type's name in the app's language.
String eventTypeLabel(BuildContext context, String type) => switch (type) {
      'REUNION' => context.l10n.evReunion,
      'WEDDING' => context.l10n.evWedding,
      'NAMING' => context.l10n.evNaming,
      'FUNERAL' => context.l10n.evFuneral,
      'BIRTHDAY' => context.l10n.evBirthday,
      'MEETING' => context.l10n.evMeeting,
      _ => context.l10n.other,
    };
