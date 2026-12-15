import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../l10n/l10n.dart';

enum LegalDoc { privacy, terms }

/// Opens the Privacy Policy or Terms of Use inside the app.
void openLegal(BuildContext context, LegalDoc doc) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => LegalDocScreen(doc: doc)));

/// One legal document, fetched from the API (the single source of truth) and rendered from Markdown.
class LegalDocScreen extends ConsumerWidget {
  const LegalDocScreen({super.key, required this.doc});

  final LegalDoc doc;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final legal = ref.watch(legalProvider);
    final title = doc == LegalDoc.privacy ? context.l10n.privacyPolicy : context.l10n.termsOfUse;
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (legal.hasValue)
            IconButton(
              tooltip: 'Open in browser',
              icon: const Icon(Icons.open_in_new),
              onPressed: () => launchUrl(Uri.parse(
                  AppConfig.apiUrl + (doc == LegalDoc.privacy ? legal.value!.privacyUrl : legal.value!.termsUrl))),
            ),
        ],
      ),
      body: legal.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('$e', textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: () => ref.invalidate(legalProvider), child: const Text('Try again')),
          ]),
        ),
        data: (d) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: SimpleMarkdown(doc == LegalDoc.privacy ? d.privacyPolicy : d.termsOfUse),
          ),
        ),
      ),
    );
  }
}

/// Renders the small Markdown subset the legal documents use: # headings, paragraphs,
/// "- " bullets, **bold** and [links](url). Enough for these documents, no extra package.
class SimpleMarkdown extends StatelessWidget {
  const SimpleMarkdown(this.source, {super.key});

  final String source;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final blocks = <Widget>[];
    final para = StringBuffer();

    void flush() {
      if (para.isEmpty) return;
      blocks.add(Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text.rich(TextSpan(children: _inline(context, para.toString().trim())), style: const TextStyle(height: 1.5)),
      ));
      para.clear();
    }

    for (final raw in source.split('\n')) {
      final line = raw.trim();
      if (line.isEmpty) {
        flush();
      } else if (line.startsWith('# ')) {
        flush();
        blocks.add(Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(line.substring(2), style: theme.headlineSmall)));
      } else if (line.startsWith('## ') || line.startsWith('### ')) {
        flush();
        blocks.add(Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 8),
          child: Text(line.replaceFirst(RegExp(r'^#+ '), ''), style: theme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        ));
      } else if (line.startsWith('- ')) {
        flush();
        blocks.add(Padding(
          padding: const EdgeInsetsDirectional.only(start: 8, bottom: 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('•  '),
            Expanded(child: Text.rich(TextSpan(children: _inline(context, line.substring(2))), style: const TextStyle(height: 1.45))),
          ]),
        ));
      } else {
        para.write('$line ');
      }
    }
    flush();
    return SelectionArea(child: ListView(padding: const EdgeInsets.fromLTRB(20, 16, 20, 40), children: blocks));
  }

  static final _token = RegExp(r'\*\*(.+?)\*\*|\[([^\]]+)\]\(([^)\s]+)\)');

  List<InlineSpan> _inline(BuildContext context, String text) {
    final spans = <InlineSpan>[];
    var at = 0;
    for (final m in _token.allMatches(text)) {
      if (m.start > at) spans.add(TextSpan(text: text.substring(at, m.start)));
      if (m.group(1) != null) {
        spans.add(TextSpan(text: m.group(1), style: const TextStyle(fontWeight: FontWeight.w700)));
      } else {
        var url = m.group(3)!;
        if (url.startsWith('/')) url = AppConfig.apiUrl + url; // our own /legal/... pages
        final safe = url.startsWith('https://') || url.startsWith('http://') || url.startsWith('mailto:');
        spans.add(TextSpan(
          text: m.group(2),
          style: TextStyle(color: Theme.of(context).colorScheme.primary, decoration: TextDecoration.underline),
          recognizer: safe ? (TapGestureRecognizer()..onTap = () => launchUrl(Uri.parse(url))) : null,
        ));
      }
      at = m.end;
    }
    if (at < text.length) spans.add(TextSpan(text: text.substring(at)));
    return spans;
  }
}

/// "I agree to the Terms of Use and Privacy Policy" with tappable links. Used at sign-up and on
/// the acceptance screen.
class AgreeCheckbox extends StatelessWidget {
  const AgreeCheckbox({super.key, required this.value, required this.onChanged, this.error = false});

  final bool value;
  final ValueChanged<bool> onChanged;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final link = TextStyle(color: Theme.of(context).colorScheme.primary, decoration: TextDecoration.underline, fontWeight: FontWeight.w600);
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Checkbox(
        value: value,
        isError: error && !value,
        onChanged: (v) => onChanged(v ?? false),
      ),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text.rich(TextSpan(style: const TextStyle(height: 1.4), children: [
            TextSpan(text: context.l10n.agreePrefix),
            TextSpan(text: context.l10n.termsOfUse, style: link, recognizer: TapGestureRecognizer()..onTap = () => openLegal(context, LegalDoc.terms)),
            TextSpan(text: context.l10n.agreeAnd),
            TextSpan(text: context.l10n.privacyPolicy, style: link, recognizer: TapGestureRecognizer()..onTap = () => openLegal(context, LegalDoc.privacy)),
            const TextSpan(text: '.'),
          ])),
        ),
      ),
    ]);
  }
}

/// Shown after login when the user hasn't accepted the current Terms & Privacy Policy
/// (a new version, or an account made before acceptance was recorded).
class TermsGateScreen extends ConsumerStatefulWidget {
  const TermsGateScreen({super.key});

  @override
  ConsumerState<TermsGateScreen> createState() => _TermsGateScreenState();
}

class _TermsGateScreenState extends ConsumerState<TermsGateScreen> {
  bool _agree = false;
  bool _tried = false;
  bool _busy = false;
  String? _error;

  Future<void> _accept() async {
    setState(() => _tried = true);
    if (!_agree) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final version = (await ref.read(apiProvider).legalDocuments()).version;
      final user = await ref.read(apiProvider).acceptTerms(version);
      ref.read(authProvider.notifier).updated(user);
    } catch (e) {
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Icon(Icons.privacy_tip_outlined, size: 48, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 16),
                Text(context.l10n.ourTermsTitle, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(
                  context.l10n.ourTermsBody,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: IranColors.muted, height: 1.45),
                ),
                const SizedBox(height: 20),
                Row(children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => openLegal(context, LegalDoc.terms),
                      icon: const Icon(Icons.description_outlined),
                      label: Text(context.l10n.termsOfUse),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => openLegal(context, LegalDoc.privacy),
                      icon: const Icon(Icons.lock_outline),
                      label: Text(context.l10n.privacyPolicy),
                    ),
                  ),
                ]),
                const SizedBox(height: 16),
                AgreeCheckbox(value: _agree, error: _tried, onChanged: (v) => setState(() => _agree = v)),
                if (_tried && !_agree)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 12, top: 4),
                    child: Text('Tick the box to continue.', style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _busy ? null : _accept,
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  child: _busy
                      ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Accept and continue'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _busy ? null : () => ref.read(authProvider.notifier).logout(),
                  child: const Text('Not now (log out)'),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Asks for explicit consent before the first health record (sensitive personal data under the
/// Nigeria Data Protection Act 2023). Returns true once consent is recorded.
Future<bool> ensureHealthConsent(BuildContext context, WidgetRef ref) async {
  final user = ref.read(authProvider).valueOrNull;
  if (user == null) return false;
  if (user.healthConsent) return true;
  final ok = await showDialog<bool>(
    context: context,
    builder: (d) => AlertDialog(
      icon: const Icon(Icons.health_and_safety_outlined),
      title: Text(context.l10n.healthConsentTitle),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            context.l10n.healthConsentBody,
            style: const TextStyle(height: 1.45),
          ),
          const SizedBox(height: 8),
          TextButton(
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () => openLegal(d, LegalDoc.privacy),
            child: Text(context.l10n.readPrivacySection5),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(d).pop(false), child: Text(context.l10n.notNow)),
        FilledButton(onPressed: () => Navigator.of(d).pop(true), child: Text(context.l10n.iAgree)),
      ],
    ),
  );
  if (ok != true) return false;
  try {
    final updated = await ref.read(apiProvider).setHealthConsent(true);
    ref.read(authProvider.notifier).updated(updated);
    return true;
  } catch (e) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    return false;
  }
}
