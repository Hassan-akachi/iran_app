import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/iran_logo.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../legal/legal_screens.dart';
import '../../l10n/l10n.dart';

/// Log in or create an account (one screen, toggled).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  bool _register = false;
  bool _agree = false; // Terms & Privacy box (sign-up only)
  bool _triedSubmit = false;
  bool _busy = false;
  bool _showPassword = false;
  bool _slow = false; // the free server may be waking up
  Timer? _slowTimer;
  String? _error;

  @override
  void dispose() {
    _slowTimer?.cancel();
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _triedSubmit = true);
    if (!_form.currentState!.validate()) return;
    if (_register && !_agree) return; // the box shows its error state
    setState(() {
      _busy = true;
      _error = null;
      _slow = false;
    });
    _slowTimer = Timer(const Duration(seconds: 6), () {
      if (mounted) setState(() => _slow = true);
    });
    try {
      final auth = ref.read(authProvider.notifier);
      if (_register) {
        await auth.register(_email.text, _password.text, _name.text, acceptTerms: _agree);
      } else {
        await auth.login(_email.text, _password.text);
      }
      // Tell the OS the login worked, so Google / iCloud Keychain offers to save the password.
      TextInput.finishAutofillContext();
      // Success: the root widget sees the logged-in user and shows the families screen.
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      _slowTimer?.cancel();
      if (mounted) setState(() => _busy = false);
    }
  }

  void _useDemo() {
    _email.text = 'demo@iran.app';
    _password.text = 'Ogunleye2026!';
    setState(() => _register = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Form(
              key: _form,
              // AutofillGroup lets the password manager fill email + password together.
              child: AutofillGroup(
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: IranLogo(size: 88)),
                  const SizedBox(height: 12),
                  Text('Ìran', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineLarge),
                  const SizedBox(height: 4),
                  Text(context.l10n.tagline,
                      textAlign: TextAlign.center, style: const TextStyle(color: IranColors.muted)),
                  const SizedBox(height: 32),
                  if (_register) ...[
                    TextFormField(
                      controller: _name,
                      decoration: InputDecoration(
                        labelText: context.l10n.yourName,
                        hintText: context.l10n.yourNameHint,
                        prefixIcon: const Icon(Icons.person_outline),
                      ),
                      autofillHints: const [AutofillHints.name],
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || v.trim().isEmpty) ? context.l10n.enterYourName : null,
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextFormField(
                    controller: _email,
                    decoration: InputDecoration(
                      labelText: context.l10n.email,
                      hintText: 'you@example.com',
                      prefixIcon: const Icon(Icons.mail_outline),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    autofillHints: const [AutofillHints.email, AutofillHints.username],
                    textInputAction: TextInputAction.next,
                    validator: (v) => (v == null || !v.contains('@')) ? context.l10n.enterValidEmail : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _password,
                    decoration: InputDecoration(
                      labelText: context.l10n.password,
                      hintText: _register ? context.l10n.atLeast8 : null,
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        tooltip: _showPassword ? context.l10n.hidePassword : context.l10n.showPassword,
                        icon: Icon(_showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                        onPressed: () => setState(() => _showPassword = !_showPassword),
                      ),
                    ),
                    obscureText: !_showPassword,
                    enableSuggestions: false,
                    autocorrect: false,
                    // newPassword makes the phone suggest a strong password when signing up.
                    autofillHints: [_register ? AutofillHints.newPassword : AutofillHints.password],
                    onFieldSubmitted: (_) => _submit(),
                    validator: (v) {
                      if (v == null || v.isEmpty) return context.l10n.enterPassword;
                      if (_register && v.length < 8) return context.l10n.atLeast8;
                      return null;
                    },
                  ),
                  if (_register) ...[
                    const SizedBox(height: 8),
                    AgreeCheckbox(value: _agree, error: _triedSubmit, onChanged: (v) => setState(() => _agree = v)),
                    if (_triedSubmit && !_agree)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(start: 12),
                        child: Text(context.l10n.acceptTermsError,
                            style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12)),
                      ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                    child: _busy
                        ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(_register ? context.l10n.createAccount : context.l10n.logIn),
                  ),
                  if (_slow)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(context.l10n.wakingServerLong,
                          textAlign: TextAlign.center, style: const TextStyle(color: IranColors.muted)),
                    ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _busy ? null : () => setState(() => _register = !_register),
                    child: Text(_register ? context.l10n.haveAccount : context.l10n.createAnAccount),
                  ),
                  if (!_register)
                    TextButton(onPressed: _busy ? null : _useDemo, child: Text(context.l10n.useDemo)),
                  const SizedBox(height: 8),
                  // Wrap, not Row: "Politique de confidentialité · Conditions d’utilisation" doesn't fit
                  // on a small phone, so it moves onto two lines instead of overflowing.
                  Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    TextButton(onPressed: () => openLegal(context, LegalDoc.privacy), child: Text(context.l10n.privacyPolicy)),
                    const Text('·', style: TextStyle(color: IranColors.muted)),
                    TextButton(onPressed: () => openLegal(context, LegalDoc.terms), child: Text(context.l10n.termsOfUse)),
                  ]),
                ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
