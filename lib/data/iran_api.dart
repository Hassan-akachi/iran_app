import 'package:dio/dio.dart';

import '../core/api_client.dart';
import 'community_models.dart';
import 'models.dart';

/// One method per endpoint the app uses. Screens call these and get Dart objects or an
/// ApiException with a readable message; they never see Dio or JSON.
class IranApi {
  IranApi(this._dio);

  final Dio _dio;

  Future<T> _call<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }

  Map<String, dynamic> _map(Response<dynamic> r) => r.data as Map<String, dynamic>;
  List<dynamic> _list(Response<dynamic> r) => r.data as List<dynamic>;

  // ---------- auth ----------

  Future<Tokens> login(String email, String password) => _call(() async =>
      Tokens.fromJson(_map(await _dio.post('/auth/login', data: {'email': email, 'password': password}))));

  /// [acceptTerms]: the "I agree to the Terms and Privacy Policy" box; the server refuses false.
  Future<Tokens> register(String email, String password, String displayName, {required bool acceptTerms}) =>
      _call(() async => Tokens.fromJson(_map(await _dio.post('/auth/register', data: {
            'email': email,
            'password': password,
            'displayName': displayName,
            'acceptTerms': acceptTerms,
          }))));

  Future<void> logout(String refreshToken) =>
      _call(() => _dio.post('/auth/logout', data: {'refreshToken': refreshToken}));

  Future<AppUser> me() => _call(() async => AppUser.fromJson(_map(await _dio.get('/me'))));

  // ---------- families ----------

  Future<List<MyFamily>> myFamilies() => _call(() async =>
      _list(await _dio.get('/families')).map((x) => MyFamily.fromJson(x as Map<String, dynamic>)).toList());

  /// body: name, description, originLocation, motto, logoPublicId
  Future<MyFamily> createFamily(Map<String, dynamic> body) =>
      _call(() async => MyFamily.fromJson(_map(await _dio.post('/families', data: body))));

  Future<MyFamily> updateFamily(String familyId, Map<String, dynamic> body) =>
      _call(() async => MyFamily.fromJson(_map(await _dio.put('/families/$familyId', data: body))));

  // ---------- people & relationships ----------

  Future<Person> createPerson(String familyId, Map<String, dynamic> body) =>
      _call(() async => Person.fromJson(_map(await _dio.post('/families/$familyId/persons', data: body))));

  Future<Person> updatePerson(String familyId, String personId, Map<String, dynamic> body) => _call(
      () async => Person.fromJson(_map(await _dio.put('/families/$familyId/persons/$personId', data: body))));

  /// type: PARENT_OF (from = parent, to = child) or SPOUSE_OF.
  /// parentKind (PARENT_OF): BIRTH (default), ADOPTIVE or FOSTER. startDate (SPOUSE_OF): wedding date.
  Future<void> createRelationship(String familyId, String from, String to, String type,
          {String? parentKind, DateTime? startDate}) =>
      _call(() => _dio.post('/families/$familyId/relationships', data: {
            'fromPersonId': from,
            'toPersonId': to,
            'type': type,
            if (parentKind != null) 'parentKind': parentKind,
            if (startDate != null) 'startDate': isoDate(startDate),
          }));

  /// Change a link's details: wedding date, divorce or widowhood, or birth/adoptive/foster.
  Future<void> updateRelationship(String familyId, String relationshipId,
          {DateTime? startDate, DateTime? endDate, String? parentKind, String? endReason}) =>
      _call(() => _dio.put('/families/$familyId/relationships/$relationshipId', data: {
            'startDate': isoDate(startDate),
            'endDate': isoDate(endDate),
            'parentKind': parentKind,
            'endReason': endReason,
          }));

  Future<void> deleteRelationship(String familyId, String relationshipId) =>
      _call(() => _dio.delete('/families/$familyId/relationships/$relationshipId'));

  // ---------- calendar & events ----------

  Future<List<CalendarItem>> calendar(String familyId, DateTime from, DateTime to) => _call(() async =>
      _list(await _dio.get('/families/$familyId/calendar', queryParameters: {'from': isoDate(from), 'to': isoDate(to)}))
          .map((x) => CalendarItem.fromJson(x as Map<String, dynamic>))
          .toList());

  Future<FamilyEventDetail> event(String familyId, String eventId) =>
      _call(() async => FamilyEventDetail.fromJson(_map(await _dio.get('/families/$familyId/events/$eventId'))));

  Future<FamilyEventDetail> createEvent(String familyId, Map<String, dynamic> body) =>
      _call(() async => FamilyEventDetail.fromJson(_map(await _dio.post('/families/$familyId/events', data: body))));

  Future<FamilyEventDetail> updateEvent(String familyId, String eventId, Map<String, dynamic> body) => _call(
      () async => FamilyEventDetail.fromJson(_map(await _dio.put('/families/$familyId/events/$eventId', data: body))));

  Future<void> deleteEvent(String familyId, String eventId) =>
      _call(() => _dio.delete('/families/$familyId/events/$eventId'));

  /// status: GOING, MAYBE or NOT_GOING. Answering again replaces your answer.
  Future<FamilyEventDetail> rsvp(String familyId, String eventId, String status, int guests) => _call(() async =>
      FamilyEventDetail.fromJson(_map(await _dio.put('/families/$familyId/events/$eventId/rsvp',
          data: {'status': status, 'guests': guests}))));

  // ---------- notifications ----------

  /// platform: ANDROID, IOS or WEB. Safe to call repeatedly (upsert).
  Future<void> registerDevice(String token, String platform) =>
      _call(() => _dio.post('/me/devices', data: {'token': token, 'platform': platform}));

  Future<void> removeDevice(String token, String platform) =>
      _call(() => _dio.post('/me/devices/remove', data: {'token': token, 'platform': platform}));

  Future<ReminderSettings> reminderSettings() =>
      _call(() async => ReminderSettings.fromJson(_map(await _dio.get('/me/reminder-settings'))));

  Future<ReminderSettings> updateReminderSettings(ReminderSettings s) => _call(
      () async => ReminderSettings.fromJson(_map(await _dio.put('/me/reminder-settings', data: s.toJson()))));

  Future<Inbox> inbox() => _call(() async => Inbox.fromJson(_map(await _dio.get('/me/notifications'))));

  Future<void> markAllRead() => _call(() => _dio.post('/me/notifications/read-all'));

  /// Returns the server's message, e.g. "Queued: check your phone and the inbox".
  Future<String> sendTestNotification() =>
      _call(() async => (await _dio.post('/me/notifications/test')).data.toString());

  // ---------- uploads ----------

  /// [protect] for memory photos, videos and voice notes; profile photos and logos stay public.
  Future<UploadSignature> uploadSignature(String familyId, {bool protect = false}) =>
      _call(() async => UploadSignature.fromJson(_map(await _dio.post('/families/$familyId/uploads/signature',
          queryParameters: protect ? {'protected': true} : null))));

  Future<FamilyGraphData> graph(String familyId) =>
      _call(() async => FamilyGraphData.fromJson(_map(await _dio.get('/families/$familyId/graph'))));

  Future<Kinship> kinship(String familyId, String from, String to) => _call(() async => Kinship.fromJson(
      _map(await _dio.get('/families/$familyId/kinship', queryParameters: {'from': from, 'to': to}))));

  // ---------- invites ----------

  Future<InvitePreview> previewInvite(String code) =>
      _call(() async => InvitePreview.fromJson(_map(await _dio.get('/invites/${Uri.encodeComponent(code)}'))));

  /// Admins: a code for a relative. personId links the invite to their existing profile,
  /// so accepting it claims that profile automatically.
  Future<InviteCreated> createInvite(String familyId, {required String role, String? personId, int expiresInDays = 7}) =>
      _call(() async => InviteCreated.fromJson(_map(await _dio.post('/families/$familyId/invites', data: {
            'role': role,
            'expiresInDays': expiresInDays,
            if (personId != null) 'personId': personId,
          }))));

  /// "This is me": link my account to an existing profile on the tree.
  Future<void> claimPerson(String familyId, String personId) =>
      _call(() => _dio.put('/families/$familyId/members/me/person', data: {'personId': personId}));

  Future<MyFamily> acceptInvite(String code) =>
      _call(() async => MyFamily.fromJson(_map(await _dio.post('/invites/${Uri.encodeComponent(code)}/accept'))));

  // ---------- memories ----------

  Future<MemoryPage> memories(
    String familyId, {
    String? scope,
    int? generation,
    String? personId,
    String? cursor,
    int size = 20,
  }) =>
      _call(() async {
        final query = <String, dynamic>{
          'size': size,
          if (scope != null) 'scope': scope,
          if (generation != null) 'generation': generation,
          if (personId != null) 'personId': personId,
          if (cursor != null) 'cursor': cursor,
        };
        return MemoryPage.fromJson(_map(await _dio.get('/families/$familyId/memories', queryParameters: query)));
      });

  Future<List<GenerationAlbum>> generationAlbums(String familyId) => _call(() async =>
      _list(await _dio.get('/families/$familyId/generations'))
          .map((x) => GenerationAlbum.fromJson(x as Map<String, dynamic>))
          .toList());

  /// The same idempotencyKey on a retry returns the first result instead of a duplicate.
  Future<Memory> createMemory(String familyId, Map<String, dynamic> body, {required String idempotencyKey}) =>
      _call(() async => Memory.fromJson(_map(await _dio.post(
            '/families/$familyId/memories',
            data: body,
            options: Options(headers: {'Idempotency-Key': idempotencyKey}),
          ))));

  /// Who a NUCLEAR / EXTENDED / FAMILY audience contains. [anchorPersonId] null = my own profile.
  Future<AudiencePreview> audiencePreview(String familyId, String audience, {String? anchorPersonId}) =>
      _call(() async => AudiencePreview.fromJson(_map(await _dio.get(
            '/families/$familyId/memories/audience-preview',
            queryParameters: {'audience': audience, if (anchorPersonId != null) 'anchorPersonId': anchorPersonId},
          ))));

  /// Change only who may see a memory (the writer only).
  Future<Memory> setMemoryAudience(String familyId, String memoryId, Map<String, dynamic> body) =>
      _call(() async => Memory.fromJson(
          _map(await _dio.put('/families/$familyId/memories/$memoryId/audience', data: body))));

  // ---------------------------------------------------------------- health

  Future<HealthSummary> health(String familyId, String personId) => _call(() async =>
      HealthSummary.fromJson(_map(await _dio.get('/families/$familyId/persons/$personId/health'))));

  Future<HealthRecord> addHealthRecord(String familyId, String personId, Map<String, dynamic> body) =>
      _call(() async => HealthRecord.fromJson(
          _map(await _dio.post('/families/$familyId/persons/$personId/health', data: body))));

  Future<HealthRecord> updateHealthRecord(String familyId, String personId, String recordId, Map<String, dynamic> body) =>
      _call(() async => HealthRecord.fromJson(
          _map(await _dio.put('/families/$familyId/persons/$personId/health/$recordId', data: body))));

  Future<void> deleteHealthRecord(String familyId, String personId, String recordId) =>
      _call(() => _dio.delete('/families/$familyId/persons/$personId/health/$recordId'));

  // ---------------------------------------------------------------- GEDCOM

  /// The tree as a .ged file: (file name, bytes).
  Future<(String, List<int>)> exportGedcom(String familyId) => _call(() async {
        final r = await _dio.get<List<int>>('/families/$familyId/gedcom',
            options: Options(responseType: ResponseType.bytes));
        final disposition = r.headers.value('content-disposition') ?? '';
        final match = RegExp(r'filename="?([^";]+)"?').firstMatch(disposition);
        return (match?.group(1) ?? 'family-tree.ged', r.data ?? const <int>[]);
      });

  /// Preview (dryRun) or import a .ged file. The file is sent as UTF-8 text.
  Future<GedcomImportResult> importGedcom(String familyId, String text, {required bool dryRun}) => _call(() async =>
      GedcomImportResult.fromJson(_map(await _dio.post(
        '/families/$familyId/gedcom/import',
        queryParameters: {'dryRun': dryRun},
        data: text,
        options: Options(contentType: 'text/plain; charset=utf-8', sendTimeout: const Duration(minutes: 2),
            receiveTimeout: const Duration(minutes: 2)),
      ))));

  // ---------------------------------------------------------------- relationship words

  Future<String> kinshipLanguage() => _call(() async =>
      (_map(await _dio.get('/me/preferences')))['kinshipLanguage'] as String? ?? 'EN');

  Future<String> setKinshipLanguage(String code) => _call(() async =>
      (_map(await _dio.put('/me/preferences', data: {'kinshipLanguage': code})))['kinshipLanguage'] as String);

  Future<KinshipTerms> kinshipTerms(String familyId, String lang) => _call(() async => KinshipTerms.fromJson(
      _map(await _dio.get('/families/$familyId/kinship-terms', queryParameters: {'lang': lang}))));

  /// {key: word}; null or '' resets a word to the default.
  Future<KinshipTerms> updateKinshipTerms(String familyId, String lang, Map<String, String?> changes) =>
      _call(() async => KinshipTerms.fromJson(_map(await _dio.put('/families/$familyId/kinship-terms',
          queryParameters: {'lang': lang}, data: changes))));

  // ---------------------------------------------------------------- migration map

  Future<FamilyMap> familyMap(String familyId) =>
      _call(() async => FamilyMap.fromJson(_map(await _dio.get('/families/$familyId/map'))));

  // ---------------------------------------------------------------- legal

  Future<LegalDocuments> legalDocuments() =>
      _call(() async => LegalDocuments.fromJson(_map(await _dio.get('/legal'))));

  Future<AppUser> acceptTerms(String version) =>
      _call(() async => AppUser.fromJson(_map(await _dio.post('/me/legal/accept', data: {'version': version}))));

  /// true gives explicit consent for health information; false withdraws it.
  Future<AppUser> setHealthConsent(bool consent) => _call(
      () async => AppUser.fromJson(_map(await _dio.put('/me/legal/health-consent', data: {'consent': consent}))));

  /// Deletes the signed-in account for good. [confirm] must be the word DELETE.
  Future<void> deleteAccount({required String password, required String confirm}) =>
      _call(() => _dio.post('/me/delete', data: {'password': password, 'confirm': confirm}));

  // ---------------------------------------------------------------- remembrance

  Future<Remembrance> remembrance(String familyId, String personId) => _call(() async =>
      Remembrance.fromJson(_map(await _dio.get('/families/$familyId/persons/$personId/remembrance'))));

  /// Light a candle; with [message] it's also a written tribute.
  Future<Remembrance> addTribute(String familyId, String personId, {String? message}) => _call(() async =>
      Remembrance.fromJson(_map(await _dio.post('/families/$familyId/persons/$personId/remembrance/tributes',
          data: {'message': message}))));

  Future<Remembrance> deleteTribute(String familyId, String personId, String tributeId) => _call(() async =>
      Remembrance.fromJson(
          _map(await _dio.delete('/families/$familyId/persons/$personId/remembrance/tributes/$tributeId'))));

  // ---------------------------------------------------------------- dues

  Future<List<Dues>> dues(String familyId) => _call(() async =>
      [for (final d in _list(await _dio.get('/families/$familyId/dues'))) Dues.fromJson(d as Map<String, dynamic>)]);

  Future<Dues> duesDetail(String familyId, String duesId) =>
      _call(() async => Dues.fromJson(_map(await _dio.get('/families/$familyId/dues/$duesId'))));

  /// [body]: title, description, amountMinor, currency, dueDate (yyyy-mm-dd), visibility, payerIds, version.
  Future<Dues> saveDues(String familyId, Map<String, dynamic> body, {String? duesId}) => _call(() async => Dues.fromJson(
      _map(duesId == null
          ? await _dio.post('/families/$familyId/dues', data: body)
          : await _dio.put('/families/$familyId/dues/$duesId', data: body))));

  Future<Dues> closeDues(String familyId, String duesId, bool closed) => _call(() async =>
      Dues.fromJson(_map(await _dio.put('/families/$familyId/dues/$duesId/closed', data: {'closed': closed}))));

  Future<void> deleteDues(String familyId, String duesId) => _call(() => _dio.delete('/families/$familyId/dues/$duesId'));

  Future<Dues> addPayment(String familyId, String duesId,
          {required String personId, required int amountMinor, required DateTime paidOn, required String method, String? note}) =>
      _call(() async => Dues.fromJson(_map(await _dio.post('/families/$familyId/dues/$duesId/payments', data: {
            'personId': personId,
            'amountMinor': amountMinor,
            'paidOn': paidOn.toIso8601String().substring(0, 10),
            'method': method,
            'note': note,
          }))));

  Future<Dues> deletePayment(String familyId, String duesId, String paymentId) => _call(() async =>
      Dues.fromJson(_map(await _dio.delete('/families/$familyId/dues/$duesId/payments/$paymentId'))));
}
