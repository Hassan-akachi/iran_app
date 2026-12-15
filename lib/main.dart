import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'core/data_saver.dart';
import 'core/offline.dart';
import 'l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/animated_splash.dart';
import 'core/iran_logo.dart';
import 'core/push_service.dart';
import 'core/theme.dart';
import 'core/theme_mode.dart';
import 'data/providers.dart';
import 'features/auth/login_screen.dart';
import 'features/families/families_screen.dart';
import 'features/legal/legal_screens.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  DataSaver.load(); // not awaited: photos start in normal quality for a split second at most
  // ProviderScope holds all Riverpod state for the app.
  runApp(const ProviderScope(child: IranApp()));
}

class IranApp extends ConsumerStatefulWidget {
  const IranApp({super.key});

  @override
  ConsumerState<IranApp> createState() => _IranAppState();
}

class _IranAppState extends ConsumerState<IranApp> {
  /// The splash stays until BOTH its intro animation has played and we know who is logged in.
  bool _introDone = false;
  bool _slow = false;
  Timer? _slowTimer;

  @override
  void initState() {
    super.initState();
    _slowTimer = Timer(const Duration(seconds: 6), () {
      if (mounted) setState(() => _slow = true);
    });
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final showSplash = !_introDone || auth.isLoading;

    final Widget home;
    if (showSplash) {
      home = AnimatedSplash(
        key: const ValueKey('splash'),
        message: _slow && auth.isLoading ? context.l10n.wakingServer : null,
        onIntroFinished: () => setState(() => _introDone = true),
      );
    } else {
      home = auth.when(
        data: (user) => user == null
            ? const LoginScreen(key: ValueKey('login'))
            // A new (or never accepted) version of the Terms & Privacy Policy comes first.
            : user.needsTerms
                ? const TermsGateScreen(key: ValueKey('terms'))
                : const _SignedIn(key: ValueKey('families')),
        loading: () => const SizedBox.shrink(),
        error: (e, _) => _StartupError(message: '$e', onRetry: () => ref.invalidate(authProvider)),
      );
    }

    return MaterialApp(
      // A new key when the user changes (login/logout) rebuilds the navigator,
      // so no screen from the previous session stays on the stack.
      key: ValueKey(auth.valueOrNull?.id ?? 'logged-out'),
      onGenerateTitle: (context) => context.l10n.appName,
      scaffoldMessengerKey: PushService.messengerKey,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      darkTheme: buildTheme(dark: true),
      themeMode: ref.watch(themeModeProvider),
      // English, French and Arabic. null = the phone's language (falls back to English).
      // Arabic flips the whole layout right to left.
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      // Dates formatted outside widgets (formatDate) use Intl's default locale: keep it in step.
      builder: (context, child) {
        Intl.defaultLocale = Localizations.localeOf(context).languageCode;
        // Offline: a strip under the app (the screens show the last saved data meanwhile).
        return Column(children: [
          Expanded(child: child!),
          ValueListenableBuilder<bool>(
            valueListenable: OfflineCache.online,
            builder: (context, online, _) => online ? const SizedBox.shrink() : const _OfflineBanner(),
          ),
        ]);
      },
      // Cross-fade from the splash into the first real screen.
      home: AnimatedSwitcher(duration: const Duration(milliseconds: 500), child: home),
    );
  }
}

/// Logged in: start push notifications once, then show the families screen.
class _SignedIn extends ConsumerStatefulWidget {
  const _SignedIn({super.key});

  @override
  ConsumerState<_SignedIn> createState() => _SignedInState();
}

class _SignedInState extends ConsumerState<_SignedIn> {
  @override
  void initState() {
    super.initState();
    PushService.instance.start(
      ref.read(apiProvider),
      // A reminder arrived while the app is open: refresh the bell badge.
      onMessage: () => ref.invalidate(inboxProvider),
    );
  }

  @override
  Widget build(BuildContext context) => const FamiliesScreen();
}

class _StartupError extends StatelessWidget {
  const _StartupError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const IranLogo(size: 72),
            const SizedBox(height: 20),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: IranColors.muted)),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: Text(context.l10n.tryAgain)),
          ]),
        ),
      ),
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) => Material(
        color: const Color(0xFF3A3F4B),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(children: [
              const Icon(Icons.cloud_off_outlined, color: Colors.white, size: 18),
              const SizedBox(width: 10),
              Expanded(child: Text(context.l10n.offlineBanner, style: const TextStyle(color: Colors.white, fontSize: 13))),
            ]),
          ),
        ),
      );
}
