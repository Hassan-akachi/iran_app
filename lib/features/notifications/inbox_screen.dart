import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'reminder_settings_screen.dart';
import '../../l10n/l10n.dart';

/// Every reminder the server sent, newest first. Opening the inbox marks them read.
class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  @override
  void initState() {
    super.initState();
    // Mark read after the first frame, then refresh the badge.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await ref.read(apiProvider).markAllRead();
      } catch (_) {}
      if (mounted) ref.invalidate(inboxProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    final inbox = ref.watch(inboxProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.notifications),
        actions: [
          IconButton(
            tooltip: context.l10n.reminderSettings,
            icon: const Icon(Icons.tune),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const ReminderSettingsScreen())),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(inboxProvider.future),
        child: inbox.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(children: [Padding(padding: const EdgeInsets.all(32), child: Text('$e'))]),
          data: (box) => box.items.isEmpty
              ? ListView(children: [
                  Padding(
                    padding: const EdgeInsets.all(40),
                    child: Text(
                      context.l10n.inboxEmpty,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: IranColors.muted),
                    ),
                  ),
                ])
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: box.items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) => _NotificationTile(n: box.items[i]),
                ),
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.n});

  final AppNotification n;

  @override
  Widget build(BuildContext context) {
    final icon = switch (n.kind) {
      'BIRTHDAY' => Icons.cake_outlined,
      'WEDDING_ANNIVERSARY' => Icons.favorite_outline,
      'REMEMBRANCE' => Icons.local_florist_outlined,
      'EVENT' => Icons.event_outlined,
      _ => Icons.notifications_outlined,
    };
    final when = MaterialLocalizations.of(context).formatShortDate(n.createdAt.toLocal());
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
        child: Icon(icon, color: Theme.of(context).colorScheme.primary),
      ),
      title: Text(n.title, style: TextStyle(fontWeight: n.read ? FontWeight.w400 : FontWeight.w700)),
      subtitle: Text([n.body, when].whereType<String>().join('\n')),
      isThreeLine: n.body != null,
    );
  }
}
