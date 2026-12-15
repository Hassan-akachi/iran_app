import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api_client.dart';
import '../core/offline.dart';
import '../core/push_service.dart';
import '../core/token_store.dart';
import 'iran_api.dart';
import 'community_models.dart';
import 'models.dart';

/// Riverpod providers: each one is a piece of app state or a service that screens "watch".
/// When the data a provider depends on changes, the screens watching it rebuild.

final tokenStoreProvider = Provider<TokenStore>((ref) => TokenStore());

final apiProvider = Provider<IranApi>((ref) {
  final client = ApiClient(
    ref.watch(tokenStoreProvider),
    // Refresh token rejected → back to the login screen.
    onSessionExpired: () => ref.read(authProvider.notifier).sessionExpired(),
  );
  return IranApi(client.dio);
});

/// The logged-in user, or null when logged out.
final authProvider = AsyncNotifierProvider<AuthController, AppUser?>(AuthController.new);

class AuthController extends AsyncNotifier<AppUser?> {
  @override
  Future<AppUser?> build() async {
    final tokens = ref.read(tokenStoreProvider);
    if (await tokens.refreshToken() == null) return null; // never logged in on this device
    try {
      return await ref.read(apiProvider).me();
    } on ApiException catch (e) {
      if (e.status == 401) {
        await tokens.clear();
        return null;
      }
      rethrow; // e.g. server asleep: the app shows "try again"
    }
  }

  Future<void> login(String email, String password) async {
    final api = ref.read(apiProvider);
    final t = await api.login(email.trim(), password);
    await ref.read(tokenStoreProvider).save(t.accessToken, t.refreshToken);
    state = AsyncData(await api.me());
  }

  Future<void> register(String email, String password, String displayName, {required bool acceptTerms}) async {
    final api = ref.read(apiProvider);
    final t = await api.register(email.trim(), password, displayName.trim(), acceptTerms: acceptTerms);
    await ref.read(tokenStoreProvider).save(t.accessToken, t.refreshToken);
    state = AsyncData(await api.me());
  }

  Future<void> logout() async {
    await OfflineCache.instance.clear(); // family data mustn't stay for the next person
    final store = ref.read(tokenStoreProvider);
    // Stop this phone getting the account's reminders (needs the token, so before clearing it).
    await PushService.instance.stop(ref.read(apiProvider));
    final refresh = await store.refreshToken();
    if (refresh != null) {
      try {
        await ref.read(apiProvider).logout(refresh);
      } catch (_) {
        // Logging out locally matters more than telling the server.
      }
    }
    await store.clear();
    state = const AsyncData(null);
  }

  void sessionExpired() {
    OfflineCache.instance.clear();
    state = const AsyncData(null);
  }

  /// After the server deleted the account: its tokens and devices are already gone there,
  /// so clear this phone without calling logout.
  Future<void> accountDeleted() async {
    PushService.instance.forget();
    await OfflineCache.instance.clear();
    await ref.read(tokenStoreProvider).clear();
    state = const AsyncData(null);
  }

  /// After accepting new Terms or changing health consent: the server returns the updated user.
  void updated(AppUser user) => state = AsyncData(user);
}

final myFamiliesProvider = FutureProvider.autoDispose<List<MyFamily>>(
  (ref) => ref.watch(apiProvider).myFamilies(),
);

final graphProvider = FutureProvider.autoDispose.family<FamilyGraphData, String>(
  (ref, familyId) => ref.watch(apiProvider).graph(familyId),
);

final generationAlbumsProvider = FutureProvider.autoDispose.family<List<GenerationAlbum>, String>(
  (ref, familyId) => ref.watch(apiProvider).generationAlbums(familyId),
);

/// Key for "how is <to> related to <from> in <family>".
typedef KinshipKey = ({String familyId, String from, String to});

final kinshipProvider = FutureProvider.autoDispose.family<Kinship, KinshipKey>(
  (ref, k) {
    ref.watch(kinshipLanguageProvider); // re-fetch in the new language when it changes
    return ref.watch(apiProvider).kinship(k.familyId, k.from, k.to);
  },
);

/// The latest few memories that tag a person (for their profile panel).
typedef PersonMemoriesKey = ({String familyId, String personId});

final personMemoriesProvider = FutureProvider.autoDispose.family<List<Memory>, PersonMemoriesKey>(
  (ref, k) async => (await ref.watch(apiProvider).memories(k.familyId, personId: k.personId, size: 5)).items,
);

/// Today and the next 12 months of the family calendar.
final calendarProvider = FutureProvider.autoDispose.family<List<CalendarItem>, String>((ref, familyId) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return ref.watch(apiProvider).calendar(familyId, today, today.add(const Duration(days: 365)));
});

typedef EventKey = ({String familyId, String eventId});

final eventProvider = FutureProvider.autoDispose.family<FamilyEventDetail, EventKey>(
  (ref, k) => ref.watch(apiProvider).event(k.familyId, k.eventId),
);

/// The notification inbox (and the unread count for the bell badge).
final inboxProvider = FutureProvider.autoDispose<Inbox>((ref) => ref.watch(apiProvider).inbox());

/// One person's health history, as the logged-in user is allowed to see it.
final healthProvider = FutureProvider.autoDispose.family<HealthSummary, PersonMemoriesKey>(
  (ref, k) => ref.watch(apiProvider).health(k.familyId, k.personId),
);

/// The language the user sees relationship words in (EN, YO, IG, HA, FR, AR).
final kinshipLanguageProvider = FutureProvider.autoDispose<String>((ref) => ref.watch(apiProvider).kinshipLanguage());

/// Up to 50 memories about one person (the server's page limit), for their life timeline.
final personTimelineMemoriesProvider = FutureProvider.autoDispose.family<List<Memory>, PersonMemoriesKey>(
  (ref, k) async => (await ref.watch(apiProvider).memories(k.familyId, personId: k.personId, size: 50)).items,
);

/// The family migration map (places, journeys, routes).
/// A departed relative's remembrance page (candles and tributes).
final remembranceProvider = FutureProvider.autoDispose.family<Remembrance, ({String familyId, String personId})>(
  (ref, k) => ref.watch(apiProvider).remembrance(k.familyId, k.personId),
);

final duesListProvider = FutureProvider.autoDispose.family<List<Dues>, String>(
  (ref, familyId) => ref.watch(apiProvider).dues(familyId),
);

final duesDetailProvider = FutureProvider.autoDispose.family<Dues, ({String familyId, String duesId})>(
  (ref, k) => ref.watch(apiProvider).duesDetail(k.familyId, k.duesId),
);

final familyMapProvider = FutureProvider.autoDispose.family<FamilyMap, String>(
  (ref, familyId) => ref.watch(apiProvider).familyMap(familyId),
);

/// Privacy Policy and Terms (fetched when a legal screen opens).
final legalProvider = FutureProvider<LegalDocuments>((ref) => ref.watch(apiProvider).legalDocuments());
