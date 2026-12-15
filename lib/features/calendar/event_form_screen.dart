import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models.dart';
import '../../data/providers.dart';
import '../../l10n/l10n.dart';
import 'event_screen.dart';

/// Create or edit a family event (reunion, naming ceremony, wedding, meeting...).
class EventFormScreen extends ConsumerStatefulWidget {
  const EventFormScreen({super.key, required this.family, this.event});

  final MyFamily family;
  final FamilyEventDetail? event;

  @override
  ConsumerState<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends ConsumerState<EventFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.event?.title ?? '');
  late final _location = TextEditingController(text: widget.event?.location ?? '');
  late final _description = TextEditingController(text: widget.event?.description ?? '');
  late String _type = widget.event?.type ?? 'REUNION';
  late bool _allDay = widget.event?.allDay ?? true;
  late DateTime _date = widget.event?.day ?? DateTime.now().add(const Duration(days: 7));
  late TimeOfDay _start = widget.event == null || widget.event!.allDay
      ? const TimeOfDay(hour: 12, minute: 0)
      : TimeOfDay.fromDateTime(widget.event!.startsAt.toLocal());
  late TimeOfDay? _end = widget.event?.endsAt == null ? null : TimeOfDay.fromDateTime(widget.event!.endsAt!.toLocal());
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _location.dispose();
    _description.dispose();
    super.dispose();
  }

  /// Local date + time → ISO string WITH the phone's UTC offset, e.g. 2027-01-10T18:00:00+01:00.
  /// The server stores the exact instant; every relative sees it in their own time zone.
  String _isoWithOffset(DateTime d, TimeOfDay t) {
    final local = DateTime(d.year, d.month, d.day, t.hour, t.minute);
    final off = local.timeZoneOffset;
    String two(int n) => n.abs().toString().padLeft(2, '0');
    final sign = off.isNegative ? '-' : '+';
    final base = local.toIso8601String().split('.').first;
    return '$base$sign${two(off.inHours)}:${two(off.inMinutes.remainder(60))}';
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    String? opt(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    final body = <String, dynamic>{
      'title': _title.text.trim(),
      'type': _type,
      'description': opt(_description),
      'location': opt(_location),
      'allDay': _allDay,
      if (_allDay) 'date': isoDate(_date),
      if (!_allDay) 'startsAt': _isoWithOffset(_date, _start),
      if (!_allDay && _end != null) 'endsAt': _isoWithOffset(_date, _end!),
      if (widget.event != null) 'version': widget.event!.version,
    };
    setState(() => _saving = true);
    try {
      final api = ref.read(apiProvider);
      if (widget.event == null) {
        await api.createEvent(widget.family.id, body);
      } else {
        await api.updateEvent(widget.family.id, widget.event!.id, body);
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = MaterialLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.event == null ? context.l10n.newEvent : context.l10n.editEvent),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(context.l10n.save),
            ),
          ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _title,
              decoration: InputDecoration(labelText: context.l10n.titleRequired, hintText: context.l10n.eventTitleHint),
              textCapitalization: TextCapitalization.sentences,
              maxLength: 160,
              validator: (v) => (v == null || v.trim().isEmpty) ? context.l10n.giveEventTitle : null,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: InputDecoration(labelText: context.l10n.type),
              items: [
                for (final t in FamilyEventDetail.types)
                  DropdownMenuItem(value: t, child: Text(eventTypeLabel(context, t))),
              ],
              onChanged: (v) => setState(() => _type = v ?? _type),
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: Text(context.l10n.date),
              subtitle: Text(loc.formatFullDate(_date)),
              onTap: () async {
                final now = DateTime.now();
                final d = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(now.year - 1),
                  lastDate: DateTime(now.year + 5),
                );
                if (d != null) setState(() => _date = d);
              },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.l10n.allDay),
              value: _allDay,
              onChanged: (v) => setState(() => _allDay = v),
            ),
            if (!_allDay) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.schedule),
                title: Text(context.l10n.starts),
                subtitle: Text(loc.formatTimeOfDay(_start)),
                onTap: () async {
                  final t = await showTimePicker(context: context, initialTime: _start);
                  if (t != null) setState(() => _start = t);
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.schedule_outlined),
                title: Text(context.l10n.endsOptional),
                subtitle: Text(_end == null ? context.l10n.notSet : loc.formatTimeOfDay(_end!)),
                onTap: () async {
                  final t = await showTimePicker(context: context, initialTime: _end ?? _start);
                  if (t != null) setState(() => _end = t);
                },
                trailing: _end == null
                    ? null
                    : IconButton(tooltip: context.l10n.clear, onPressed: () => setState(() => _end = null), icon: const Icon(Icons.clear)),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(context.l10n.timesNote,
                    style: const TextStyle(fontSize: 12)),
              ),
            ],
            const SizedBox(height: 8),
            TextFormField(
              controller: _location,
              decoration: InputDecoration(labelText: context.l10n.location, hintText: context.l10n.locationHint),
              maxLength: 200,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _description,
              decoration: InputDecoration(labelText: context.l10n.details, alignLabelWithHint: true),
              minLines: 3,
              maxLines: 8,
              maxLength: 4000,
            ),
          ],
        ),
      ),
    );
  }
}
