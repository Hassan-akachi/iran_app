import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../legal/legal_screens.dart';
import '../../l10n/l10n.dart';

/// The word to type, matching the server's check.
const deleteConfirmWord = 'DELETE';

/// True once the user has typed the word exactly and entered a password.
bool canDeleteAccount(String typed, String password) =>
    typed.trim() == deleteConfirmWord && password.isNotEmpty;

/// Settings → Delete my account. Explains what happens, then asks for the password and the
/// word DELETE so it can't happen by accident or on a borrowed, unlocked phone.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final _password = TextEditingController();
  final _word = TextEditingController();
  bool _busy = false;
  bool _hide = true;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _word.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(apiProvider).deleteAccount(password: _password.text, confirm: _word.text.trim());
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      final goodbye = context.l10n.accountDeleted;
      Navigator.of(context).popUntil((r) => r.isFirst);
      await ref.read(authProvider.notifier).accountDeleted();
      messenger.showSnackBar(SnackBar(content: Text(goodbye)));
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = '$e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ready = canDeleteAccount(_word.text, _password.text) && !_busy;

    Widget point(IconData icon, String text) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, size: 20, color: scheme.onSurfaceVariant),
            const SizedBox(width: 12),
            Expanded(child: Text(text)),
          ]),
        );

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.deleteMyAccount)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(context.l10n.cantBeUndone, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              Text(context.l10n.deleted, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              point(Icons.person_off_outlined, context.l10n.delAccountData),
              point(Icons.photo_library_outlined, context.l10n.delYourContent),
              point(Icons.health_and_safety_outlined, context.l10n.delYourHealth),
              point(Icons.family_restroom_outlined, context.l10n.delSoleFamilies),
              const SizedBox(height: 8),
              Text(context.l10n.kept, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              point(Icons.account_tree_outlined, context.l10n.keptProfile),
              point(Icons.workspace_premium_outlined, context.l10n.keptFamilies),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => openLegal(context, LegalDoc.privacy),
                child: Text(context.l10n.readPrivacy),
              ),
              const Divider(height: 32),
              TextField(
                controller: _password,
                obscureText: _hide,
                autofillHints: const [AutofillHints.password],
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: context.l10n.yourPassword,
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    tooltip: _hide ? context.l10n.showPassword : context.l10n.hidePassword,
                    icon: Icon(_hide ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _hide = !_hide),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('delete-word'),
                controller: _word,
                textCapitalization: TextCapitalization.characters,
                autocorrect: false,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: context.l10n.typeToConfirm(deleteConfirmWord),
                  border: const OutlineInputBorder(),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: TextStyle(color: scheme.error)),
              ],
              const SizedBox(height: 20),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: scheme.error, foregroundColor: scheme.onError),
                onPressed: ready ? _delete : null,
                icon: _busy
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.delete_forever_outlined),
                label: Text(context.l10n.deleteForGood),
              ),
              const SizedBox(height: 12),
              Text(
                context.l10n.exportFirst,
                style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
