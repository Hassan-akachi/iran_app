import 'package:intl/intl.dart';
// Plain Dart classes for the API's JSON. Field names match the Spring DTOs exactly.

DateTime? _date(dynamic v) => v == null ? null : DateTime.parse(v as String);

/// "2026-12-12" for the API.
String? isoDate(DateTime? d) => d?.toIso8601String().substring(0, 10);

/// "12 Mar 2026", "12 mars 2026", "١٢ مارس ٢٠٢٦": in the app's language (Intl.defaultLocale,
/// set by the app from the chosen language).
String? formatDate(DateTime? d) {
  if (d == null) return null;
  return DateFormat('d MMM y').format(d);
}

class Tokens {
  Tokens(this.accessToken, this.refreshToken);

  final String accessToken;
  final String refreshToken;

  factory Tokens.fromJson(Map<String, dynamic> j) =>
      Tokens(j['accessToken'] as String, j['refreshToken'] as String);
}

class AppUser {
  AppUser({
    required this.id,
    required this.email,
    required this.displayName,
    this.currentTermsVersion,
    this.needsTerms = false,
    this.healthConsent = false,
  });

  final String id;
  final String email;
  final String displayName;

  /// The Terms & Privacy Policy version the server wants accepted.
  final String? currentTermsVersion;

  /// True when this user hasn't accepted [currentTermsVersion] (new version, or an older account).
  final bool needsTerms;

  /// Explicit consent to store health information (sensitive data); needed before adding any.
  final bool healthConsent;

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: j['id'] as String,
        email: j['email'] as String,
        displayName: j['displayName'] as String,
        currentTermsVersion: j['currentTermsVersion'] as String?,
        needsTerms: j['needsTerms'] as bool? ?? false,
        healthConsent: j['healthConsent'] as bool? ?? false,
      );
}

/// The Privacy Policy and Terms of Use, as Markdown, plus their public web addresses.
class LegalDocuments {
  LegalDocuments(this.version, this.privacyPolicy, this.termsOfUse, this.privacyUrl, this.termsUrl);
  final String version;
  final String privacyPolicy;
  final String termsOfUse;
  final String privacyUrl;
  final String termsUrl;

  factory LegalDocuments.fromJson(Map<String, dynamic> j) => LegalDocuments(
        j['version'] as String,
        j['privacyPolicy'] as String,
        j['termsOfUse'] as String,
        j['privacyUrl'] as String,
        j['termsUrl'] as String,
      );
}

class MyFamily {
  MyFamily({
    required this.id,
    required this.name,
    this.description,
    this.originLocation,
    this.motto,
    this.logoPublicId,
    this.logoUrl,
    required this.myRole,
    this.myPersonId,
  });

  final String id;
  final String name;
  final String? description;
  final String? originLocation;
  final String? motto;
  final String? logoPublicId;
  final String? logoUrl;
  final String myRole; // OWNER, ADMIN, EDITOR, CONTRIBUTOR, VIEWER
  final String? myPersonId;

  /// Same family, now linked to [personId] on the tree (after "This is me").
  MyFamily withMyPerson(String personId) => MyFamily(
        id: id,
        name: name,
        description: description,
        originLocation: originLocation,
        motto: motto,
        logoPublicId: logoPublicId,
        logoUrl: logoUrl,
        myRole: myRole,
        myPersonId: personId,
      );

  bool get canEditTree => const ['OWNER', 'ADMIN', 'EDITOR'].contains(myRole);
  bool get canAddMemories => myRole != 'VIEWER';
  bool get canManage => const ['OWNER', 'ADMIN'].contains(myRole);

  factory MyFamily.fromJson(Map<String, dynamic> j) => MyFamily(
        id: j['id'] as String,
        name: j['name'] as String,
        description: j['description'] as String?,
        originLocation: j['originLocation'] as String?,
        motto: j['motto'] as String?,
        logoPublicId: j['logoPublicId'] as String?,
        logoUrl: j['logoUrl'] as String?,
        myRole: j['myRole'] as String,
        myPersonId: j['myPersonId'] as String?,
      );
}

/// One social profile. platform: FACEBOOK, INSTAGRAM, X, LINKEDIN, TIKTOK, WHATSAPP, YOUTUBE, WEBSITE.
class SocialLinkItem {
  SocialLinkItem(this.platform, this.url);

  final String platform;
  final String url;

  static const platforms = ['WHATSAPP', 'FACEBOOK', 'INSTAGRAM', 'X', 'LINKEDIN', 'TIKTOK', 'YOUTUBE', 'WEBSITE'];

  static String label(String platform) => switch (platform) {
        'WHATSAPP' => 'WhatsApp',
        'FACEBOOK' => 'Facebook',
        'INSTAGRAM' => 'Instagram',
        'X' => 'X',
        'LINKEDIN' => 'LinkedIn',
        'TIKTOK' => 'TikTok',
        'YOUTUBE' => 'YouTube',
        _ => 'Website',
      };

  factory SocialLinkItem.fromJson(Map<String, dynamic> j) =>
      SocialLinkItem(j['platform'] as String, j['url'] as String);
}

/// Someone on the tree. NOT an account: a great-grandfather or a newborn has a profile too.
class Person {
  Person({
    required this.id,
    required this.displayName,
    required this.firstName,
    this.middleName,
    this.lastName,
    this.maidenName,
    this.preferredName,
    required this.gender,
    this.birthDate,
    this.deathDate,
    this.living = true,
    this.placeOfBirth,
    this.hometown,
    this.residence,
    this.occupation,
    this.education,
    this.biography,
    this.nameMeaning,
    this.oriki,
    this.currentAddress,
    this.phone,
    this.socialLinks = const [],
    this.profilePhotoPublicId,
    this.profilePhotoUrl,
    this.generation,
    this.version = 0,
  });

  final String id;
  final String displayName;
  final String firstName;
  final String? middleName;
  final String? lastName;
  final String? maidenName;
  final String? preferredName;
  final String gender; // MALE, FEMALE, UNKNOWN
  final DateTime? birthDate;
  final DateTime? deathDate;
  final bool living;
  final String? placeOfBirth;
  final String? hometown;

  /// Town or city they live in now (or last lived in). Drives the migration map.
  final String? residence;
  final String? occupation;
  final String? education;
  final String? biography;
  final String? nameMeaning;

  /// Oríkì: praise poetry of the person or their lineage (line breaks matter).
  final String? oriki;
  final String? currentAddress;
  final String? phone;
  final List<SocialLinkItem> socialLinks;
  final String? profilePhotoPublicId;
  final String? profilePhotoUrl;
  final int? generation;
  final int version;

  String get fullName {
    final base = [firstName, middleName, lastName].whereType<String>().join(' ');
    return maidenName == null ? base : '$base (née $maidenName)';
  }

  String get years {
    final b = birthDate?.year;
    final d = deathDate?.year;
    if (b == null && d == null) return living ? '' : 'Deceased';
    if (d == null) return living ? 'b. $b' : '$b – ?';
    return '${b ?? '?'} – $d';
  }

  /// "Pa Adewale" → "A" + family initial "O"
  String get initials {
    final words = displayName.split(' ').where((w) => w.isNotEmpty && !const ['Pa', 'Mama', 'Chief', 'Dr.'].contains(w));
    final first = words.isEmpty ? '?' : words.first[0];
    final last = (lastName ?? '').isEmpty ? '' : lastName![0];
    return (first + last).toUpperCase();
  }

  factory Person.fromJson(Map<String, dynamic> j) => Person(
        id: j['id'] as String,
        displayName: j['displayName'] as String,
        firstName: j['firstName'] as String,
        middleName: j['middleName'] as String?,
        lastName: j['lastName'] as String?,
        maidenName: j['maidenName'] as String?,
        preferredName: j['preferredName'] as String?,
        gender: (j['gender'] as String?) ?? 'UNKNOWN',
        birthDate: _date(j['birthDate']),
        deathDate: _date(j['deathDate']),
        living: (j['living'] as bool?) ?? true,
        placeOfBirth: j['placeOfBirth'] as String?,
        hometown: j['hometown'] as String?,
        residence: j['residence'] as String?,
        occupation: j['occupation'] as String?,
        education: j['education'] as String?,
        biography: j['biography'] as String?,
        nameMeaning: j['nameMeaning'] as String?,
        oriki: j['oriki'] as String?,
        currentAddress: j['currentAddress'] as String?,
        phone: j['phone'] as String?,
        socialLinks: ((j['socialLinks'] as List?) ?? const [])
            .map((x) => SocialLinkItem.fromJson(x as Map<String, dynamic>))
            .toList(),
        profilePhotoPublicId: j['profilePhotoPublicId'] as String?,
        profilePhotoUrl: j['profilePhotoUrl'] as String?,
        generation: j['generation'] as int?,
        version: (j['version'] as int?) ?? 0,
      );
}

class Relationship {
  Relationship({
    required this.id,
    required this.from,
    required this.to,
    required this.type,
    this.startDate,
    this.endDate,
    this.parentKind,
    this.endReason,
  });

  final String id;
  final String from;
  final String to;
  final String type; // PARENT_OF or SPOUSE_OF
  /// SPOUSE_OF: wedding date. PARENT_OF: adoption or fostering date, if any.
  final DateTime? startDate;
  /// SPOUSE_OF: when the marriage ended (divorce, separation or a partner's death).
  final DateTime? endDate;
  /// PARENT_OF: BIRTH, ADOPTIVE or FOSTER.
  final String? parentKind;
  /// SPOUSE_OF: DIVORCED, SEPARATED or WIDOWED (null = still married, or not recorded).
  final String? endReason;

  bool get isParent => type == 'PARENT_OF';
  bool get isBirth => !isParent || (parentKind ?? 'BIRTH') == 'BIRTH';
  /// Divorced or separated: drawn dashed, and the words say "former".
  bool get endedByChoice => endReason == 'DIVORCED' || endReason == 'SEPARATED';

  static const parentKinds = ['BIRTH', 'ADOPTIVE', 'FOSTER'];
  static const endReasons = ['DIVORCED', 'SEPARATED', 'WIDOWED'];

  factory Relationship.fromJson(Map<String, dynamic> j) => Relationship(
        id: j['id'] as String,
        from: j['fromPersonId'] as String,
        to: j['toPersonId'] as String,
        type: j['type'] as String,
        startDate: _date(j['startDate']),
        endDate: _date(j['endDate']),
        parentKind: j['parentKind'] as String?,
        endReason: j['endReason'] as String?,
      );
}

/// GET /families/{id}/graph, plus quick lookups the screens need.
class FamilyGraphData {
  FamilyGraphData({required this.familyName, required this.generations, required this.people, required this.relationships}) {
    for (final p in people) {
      byId[p.id] = p;
    }
    for (final r in relationships) {
      if (r.isParent) {
        (parents[r.to] ??= []).add(r.from);
        (children[r.from] ??= []).add(r.to);
      } else {
        (spouses[r.from] ??= []).add(r.to);
        (spouses[r.to] ??= []).add(r.from);
      }
      _byPair[_pairKey(r.from, r.to, r.isParent)] = r;
    }
    // Several spouses: oldest marriage first (1st wife, 2nd wife...); unknown dates last.
    for (final entry in spouses.entries) {
      entry.value.sort((a, b) {
        final da = marriage(entry.key, a)?.startDate, db = marriage(entry.key, b)?.startDate;
        if (da == null && db == null) return 0;
        if (da == null) return 1;
        if (db == null) return -1;
        return da.compareTo(db);
      });
    }
  }

  final Map<String, Relationship> _byPair = {};

  static String _pairKey(String a, String b, bool parent) =>
      parent ? '$a>$b' : (a.compareTo(b) < 0 ? '$a|$b' : '$b|$a');

  /// The SPOUSE_OF link between two people, if any.
  Relationship? marriage(String a, String b) => _byPair[_pairKey(a, b, false)];

  /// The PARENT_OF link from parent to child, if any.
  Relationship? parentLink(String parent, String child) => _byPair[_pairKey(parent, child, true)];

  /// BIRTH, ADOPTIVE or FOSTER.
  String parentKindOf(String parent, String child) => parentLink(parent, child)?.parentKind ?? 'BIRTH';

  /// 1 for a first wife or husband, 2 for the second... (by wedding date), or null with one spouse.
  int? marriageOrder(String person, String spouse) {
    final all = spouses[person] ?? const <String>[];
    if (all.length < 2) return null;
    final i = all.indexOf(spouse);
    return i < 0 ? null : i + 1;
  }

  final String familyName;
  final int generations;
  final List<Person> people;
  final List<Relationship> relationships;

  final Map<String, Person> byId = {};
  final Map<String, List<String>> parents = {};
  final Map<String, List<String>> children = {};
  final Map<String, List<String>> spouses = {};

  List<Person> parentsOf(String id) => (parents[id] ?? []).map((x) => byId[x]!).toList();
  List<Person> childrenOf(String id) => (children[id] ?? []).map((x) => byId[x]!).toList();
  List<Person> spousesOf(String id) => (spouses[id] ?? []).map((x) => byId[x]!).toList();

  List<Person> siblingsOf(String id) {
    final mine = parents[id] ?? [];
    if (mine.isEmpty) return [];
    return people.where((p) => p.id != id && (parents[p.id] ?? []).any(mine.contains)).toList();
  }

  /// How a sibling is a sibling: 'full', 'half' (one shared birth parent) or 'adoptive'
  /// (linked only through adoption or fostering).
  String siblingKind(String a, String b) {
    Set<String> birth(String x) => {for (final p in parents[x] ?? const <String>[]) if (parentKindOf(p, x) == 'BIRTH') p};
    final shared = birth(a).intersection(birth(b));
    if (shared.isEmpty) return 'adoptive';
    if (shared.length == 1 && (birth(a).length >= 2 || birth(b).length >= 2)) return 'half';
    return 'full';
  }

  factory FamilyGraphData.fromJson(Map<String, dynamic> j) => FamilyGraphData(
        familyName: (j['family'] as Map<String, dynamic>)['name'] as String,
        generations: j['generations'] as int,
        people: (j['people'] as List).map((x) => Person.fromJson(x as Map<String, dynamic>)).toList(),
        relationships: (j['relationships'] as List).map((x) => Relationship.fromJson(x as Map<String, dynamic>)).toList(),
      );
}

class Kinship {
  Kinship({required this.label, required this.english, required this.language, required this.related, required this.pathNames});

  /// The word in the viewer's chosen language, e.g. "ẹ̀gbọ́n ọkùnrin" or "ابن خال".
  final String label;

  /// The English label, e.g. "brother", shown as a hint under other languages.
  final String english;

  /// EN, YO, IG, HA, FR or AR.
  final String language;
  final bool related;
  final List<String> pathNames;

  bool get translated => language != 'EN' && label != english;

  factory Kinship.fromJson(Map<String, dynamic> j) => Kinship(
        label: j['label'] as String,
        english: j['english'] as String? ?? j['label'] as String,
        language: j['language'] as String? ?? 'EN',
        related: j['related'] as bool,
        pathNames: (j['pathNames'] as List).cast<String>(),
      );
}

/// Languages for relationship words.
const kinshipLanguages = <(String, String, String)>[
  ('EN', 'English', 'sister, uncle, cousin'),
  ('YO', 'Yorùbá', 'ẹ̀gbọ́n, àbúrò, ìyá àgbà'),
  ('IG', 'Igbo', 'nwanne, nna ochie, nwadiana'),
  ('HA', 'Hausa', 'yaya, ƙane, kawu, kaka'),
  ('FR', 'Français', 'sœur, oncle, cousine'),
  ('AR', 'العربية', 'أخت، عم، ابن خال'),
];

class KinshipTermRow {
  KinshipTermRow(this.key, this.meaning, this.defaultTerm, this.term, this.custom);
  final String key;
  final String meaning;
  final String defaultTerm;
  final String term;
  final bool custom;

  factory KinshipTermRow.fromJson(Map<String, dynamic> j) => KinshipTermRow(
        j['key'] as String,
        j['meaning'] as String,
        j['defaultTerm'] as String,
        j['term'] as String,
        j['custom'] as bool? ?? false,
      );
}

class KinshipTerms {
  KinshipTerms(this.language, this.languageName, this.canEdit, this.rows);
  final String language;
  final String languageName;
  final bool canEdit;
  final List<KinshipTermRow> rows;

  factory KinshipTerms.fromJson(Map<String, dynamic> j) => KinshipTerms(
        j['language'] as String,
        j['languageName'] as String,
        j['canEdit'] as bool? ?? false,
        (j['terms'] as List).map((x) => KinshipTermRow.fromJson(x as Map<String, dynamic>)).toList(),
      );
}

class MediaItem {
  MediaItem({required this.kind, required this.url, this.thumbnailUrl});

  final String kind; // PHOTO, VIDEO, AUDIO
  final String url;
  final String? thumbnailUrl;

  factory MediaItem.fromJson(Map<String, dynamic> j) =>
      MediaItem(kind: j['kind'] as String, url: j['url'] as String, thumbnailUrl: j['thumbnailUrl'] as String?);
}

class Memory {
  Memory({
    required this.id,
    required this.scope,
    this.generation,
    required this.title,
    this.story,
    this.memoryDate,
    this.place,
    required this.personIds,
    required this.media,
    this.createdByName,
    required this.canEdit,
    this.audience = 'FAMILY',
    this.audienceAnchorId,
    this.viewerPersonIds = const [],
    this.canChangeAudience = false,
  });

  final String id;
  final String scope; // PERSONAL, GENERATION, FAMILY: what it's about
  final int? generation;
  final String title;
  final String? story;
  final DateTime? memoryDate;
  final String? place;
  final List<String> personIds;
  final List<MediaItem> media;
  final String? createdByName;
  final bool canEdit;
  /// Who may SEE it: FAMILY, NUCLEAR, EXTENDED or PEOPLE (separate from who is tagged).
  final String audience;
  /// NUCLEAR / EXTENDED: whose household.
  final String? audienceAnchorId;
  /// PEOPLE: the chosen people.
  final List<String> viewerPersonIds;
  /// Only the writer may change who sees it.
  final bool canChangeAudience;

  factory Memory.fromJson(Map<String, dynamic> j) => Memory(
        id: j['id'] as String,
        scope: j['scope'] as String,
        generation: j['generation'] as int?,
        title: j['title'] as String,
        story: j['story'] as String?,
        memoryDate: _date(j['memoryDate']),
        place: j['place'] as String?,
        personIds: (j['personIds'] as List).cast<String>(),
        media: (j['media'] as List).map((x) => MediaItem.fromJson(x as Map<String, dynamic>)).toList(),
        createdByName: j['createdByName'] as String?,
        canEdit: j['canEdit'] as bool,
        audience: (j['audience'] as String?) ?? 'FAMILY',
        audienceAnchorId: j['audienceAnchorId'] as String?,
        viewerPersonIds: ((j['viewerPersonIds'] as List?) ?? const []).cast<String>(),
        canChangeAudience: (j['canChangeAudience'] as bool?) ?? false,
      );
}

/// "Who will see this?" from GET /memories/audience-preview.
class AudiencePreview {
  AudiencePreview({required this.anchorPersonId, required this.members});

  final String? anchorPersonId;
  final List<({String personId, String name, bool hasAccount})> members;

  factory AudiencePreview.fromJson(Map<String, dynamic> j) => AudiencePreview(
        anchorPersonId: j['anchorPersonId'] as String?,
        members: [
          for (final m in (j['members'] as List).cast<Map<String, dynamic>>())
            (personId: m['personId'] as String, name: m['name'] as String, hasAccount: m['hasAccount'] as bool),
        ],
      );
}

class MemoryPage {
  MemoryPage(this.items, this.nextCursor);

  final List<Memory> items;
  final String? nextCursor;

  factory MemoryPage.fromJson(Map<String, dynamic> j) => MemoryPage(
        (j['items'] as List).map((x) => Memory.fromJson(x as Map<String, dynamic>)).toList(),
        j['nextCursor'] as String?,
      );
}

class GenerationAlbum {
  GenerationAlbum(this.generation, this.people, this.memories);

  final int generation;
  final int people;
  final int memories;

  factory GenerationAlbum.fromJson(Map<String, dynamic> j) =>
      GenerationAlbum(j['generation'] as int, (j['people'] as num).toInt(), (j['memories'] as num).toInt());
}

class InvitePreview {
  InvitePreview({required this.familyName, required this.role, this.personName, required this.status});

  final String familyName;
  final String role;
  final String? personName;
  final String status;

  factory InvitePreview.fromJson(Map<String, dynamic> j) => InvitePreview(
        familyName: j['familyName'] as String,
        role: j['role'] as String,
        personName: j['personName'] as String?,
        status: j['status'] as String,
      );
}

/// What the API returns from /uploads/signature: everything needed to upload straight to Cloudinary.
class UploadSignature {
  UploadSignature({
    required this.uploadUrl,
    required this.apiKey,
    required this.timestamp,
    required this.folder,
    required this.signature,
    this.type,
  });

  final String uploadUrl;
  final String apiKey;
  final int timestamp;
  final String folder;
  final String signature;

  /// "authenticated" for memory files: Cloudinary then serves them only at signed addresses.
  final String? type;

  factory UploadSignature.fromJson(Map<String, dynamic> j) => UploadSignature(
        uploadUrl: j['uploadUrl'] as String,
        apiKey: j['apiKey'] as String,
        timestamp: (j['timestamp'] as num).toInt(),
        folder: j['folder'] as String,
        signature: j['signature'] as String,
        type: j['type'] as String?,
      );
}

/// One line in the family calendar. kind: BIRTHDAY, WEDDING_ANNIVERSARY, REMEMBRANCE, EVENT.
/// Only EVENTs are stored; the others are worked out by the API from the tree.
class CalendarItem {
  CalendarItem({
    required this.kind,
    required this.date,
    required this.title,
    this.subtitle,
    this.years,
    this.personIds = const [],
    this.eventId,
    this.eventType,
    this.startsAt,
    this.allDay = true,
    this.location,
    this.goingCount,
    this.myStatus,
  });

  final String kind;
  final DateTime date; // the API's date (UTC date for timed events)
  final String title;
  final String? subtitle;
  final int? years;
  final List<String> personIds;
  final String? eventId;
  final String? eventType;
  final DateTime? startsAt;
  final bool allDay;
  final String? location;
  final int? goingCount;
  final String? myStatus;

  bool get isEvent => kind == 'EVENT';

  /// The day to show it on, in the phone's own time zone.
  DateTime get localDay {
    final d = (isEvent && !allDay && startsAt != null) ? startsAt!.toLocal() : date;
    return DateTime(d.year, d.month, d.day);
  }

  factory CalendarItem.fromJson(Map<String, dynamic> j) => CalendarItem(
        kind: j['kind'] as String,
        date: DateTime.parse(j['date'] as String),
        title: j['title'] as String,
        subtitle: j['subtitle'] as String?,
        years: j['years'] as int?,
        personIds: ((j['personIds'] as List?) ?? const []).cast<String>(),
        eventId: j['eventId'] as String?,
        eventType: j['eventType'] as String?,
        startsAt: j['startsAt'] == null ? null : DateTime.parse(j['startsAt'] as String),
        allDay: (j['allDay'] as bool?) ?? true,
        location: j['location'] as String?,
        goingCount: j['goingCount'] as int?,
        myStatus: j['myStatus'] as String?,
      );
}

class Attendee {
  Attendee(this.displayName, this.status, this.guests);

  final String displayName;
  final String status; // GOING, MAYBE, NOT_GOING
  final int guests;

  factory Attendee.fromJson(Map<String, dynamic> j) =>
      Attendee((j['displayName'] as String?) ?? 'Someone', j['status'] as String, (j['guests'] as int?) ?? 0);
}

class FamilyEventDetail {
  FamilyEventDetail({
    required this.id,
    required this.title,
    required this.type,
    this.description,
    this.location,
    required this.allDay,
    required this.startsAt,
    this.endsAt,
    this.createdByName,
    required this.canEdit,
    required this.goingCount,
    required this.maybeCount,
    required this.notGoingCount,
    this.myStatus,
    required this.myGuests,
    required this.attendees,
    required this.version,
  });

  final String id;
  final String title;
  final String type; // REUNION, WEDDING, NAMING, FUNERAL, BIRTHDAY, MEETING, OTHER
  final String? description;
  final String? location;
  final bool allDay;
  final DateTime startsAt;
  final DateTime? endsAt;
  final String? createdByName;
  final bool canEdit;
  final int goingCount;
  final int maybeCount;
  final int notGoingCount;
  final String? myStatus;
  final int myGuests;
  final List<Attendee> attendees;
  final int version;

  /// All-day events are stored at 12:00 UTC: read the date in UTC so it never shifts a day.
  DateTime get day => allDay ? startsAt.toUtc() : startsAt.toLocal();

  static const types = ['REUNION', 'WEDDING', 'NAMING', 'FUNERAL', 'BIRTHDAY', 'MEETING', 'OTHER'];

  static String typeLabel(String t) => switch (t) {
        'REUNION' => 'Reunion',
        'WEDDING' => 'Wedding',
        'NAMING' => 'Naming ceremony',
        'FUNERAL' => 'Funeral / remembrance',
        'BIRTHDAY' => 'Birthday party',
        'MEETING' => 'Family meeting',
        _ => 'Other',
      };

  factory FamilyEventDetail.fromJson(Map<String, dynamic> j) => FamilyEventDetail(
        id: j['id'] as String,
        title: j['title'] as String,
        type: j['type'] as String,
        description: j['description'] as String?,
        location: j['location'] as String?,
        allDay: j['allDay'] as bool,
        startsAt: DateTime.parse(j['startsAt'] as String),
        endsAt: j['endsAt'] == null ? null : DateTime.parse(j['endsAt'] as String),
        createdByName: j['createdByName'] as String?,
        canEdit: j['canEdit'] as bool,
        goingCount: j['goingCount'] as int,
        maybeCount: j['maybeCount'] as int,
        notGoingCount: j['notGoingCount'] as int,
        myStatus: j['myStatus'] as String?,
        myGuests: (j['myGuests'] as int?) ?? 0,
        attendees: (j['attendees'] as List).map((x) => Attendee.fromJson(x as Map<String, dynamic>)).toList(),
        version: (j['version'] as int?) ?? 0,
      );
}

class AppNotification {
  AppNotification({
    required this.id,
    this.familyId,
    required this.kind,
    required this.title,
    this.body,
    this.eventId,
    required this.createdAt,
    required this.read,
  });

  final String id;
  final String? familyId;
  final String kind; // BIRTHDAY, WEDDING_ANNIVERSARY, REMEMBRANCE, EVENT, TEST
  final String title;
  final String? body;
  final String? eventId;
  final DateTime createdAt;
  final bool read;

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        id: j['id'] as String,
        familyId: j['familyId'] as String?,
        kind: j['kind'] as String,
        title: j['title'] as String,
        body: j['body'] as String?,
        eventId: j['eventId'] as String?,
        createdAt: DateTime.parse(j['createdAt'] as String),
        read: j['read'] as bool,
      );
}

class Inbox {
  Inbox(this.unread, this.items);

  final int unread;
  final List<AppNotification> items;

  factory Inbox.fromJson(Map<String, dynamic> j) => Inbox(
        (j['unread'] as num).toInt(),
        (j['items'] as List).map((x) => AppNotification.fromJson(x as Map<String, dynamic>)).toList(),
      );
}

/// When to be reminded: on the day, plus [daysBefore] days ahead, at [hour] in [timeZone].
class ReminderSettings {
  ReminderSettings({
    required this.enabled,
    required this.daysBefore,
    required this.hour,
    required this.timeZone,
    this.emailReminders = false,
    this.weeklyDigest = true,
  });

  final bool enabled;
  final int daysBefore;
  final int hour;
  final String timeZone;

  /// Also email each reminder (off by default; push already covers it).
  final bool emailReminders;

  /// A Sunday-evening email about the family's week.
  final bool weeklyDigest;

  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        'daysBefore': daysBefore,
        'hour': hour,
        'timeZone': timeZone,
        'emailReminders': emailReminders,
        'weeklyDigest': weeklyDigest,
      };

  factory ReminderSettings.fromJson(Map<String, dynamic> j) => ReminderSettings(
        enabled: j['enabled'] as bool,
        daysBefore: j['daysBefore'] as int,
        hour: j['hour'] as int,
        timeZone: j['timeZone'] as String,
        emailReminders: j['emailReminders'] as bool? ?? false,
        weeklyDigest: j['weeklyDigest'] as bool? ?? true,
      );
}

/// A freshly created invite: share [code] with the relative.
class InviteCreated {
  InviteCreated({required this.code, required this.role, required this.expiresAt, this.personId});

  final String code;
  final String role;
  final DateTime expiresAt;
  final String? personId;

  factory InviteCreated.fromJson(Map<String, dynamic> j) => InviteCreated(
        code: j['code'] as String,
        role: j['role'] as String,
        expiresAt: DateTime.parse(j['expiresAt'] as String),
        personId: j['personId'] as String?,
      );
}

// ---------------------------------------------------------------- health

enum HealthCategory {
  condition('CONDITION', 'Condition', 'Conditions'),
  allergy('ALLERGY', 'Allergy', 'Allergies'),
  medication('MEDICATION', 'Medication', 'Medication'),
  surgery('SURGERY', 'Surgery or procedure', 'Surgeries & procedures'),
  genotype('GENOTYPE', 'Genotype', 'Genotype'),
  bloodGroup('BLOOD_GROUP', 'Blood group', 'Blood group'),
  causeOfDeath('CAUSE_OF_DEATH', 'Cause of death', 'Cause of death'),
  note('NOTE', 'Note', 'Notes');

  const HealthCategory(this.api, this.label, this.plural);

  /// The value the server uses, e.g. "BLOOD_GROUP".
  final String api;
  final String label;
  final String plural;

  bool get singleValue => this == genotype || this == bloodGroup;

  static HealthCategory fromApi(String v) => values.firstWhere((c) => c.api == v, orElse: () => note);
}

enum HealthVisibility {
  onlyMe('ONLY_ME', 'Only me', 'Just this person (and whoever wrote it)'),
  closeFamily('CLOSE_FAMILY', 'Close family', 'Parents, children, siblings, spouse, grandparents, grandchildren'),
  family('FAMILY', 'Whole family', 'Every member of this family on Ìran');

  const HealthVisibility(this.api, this.label, this.explain);
  final String api;
  final String label;
  final String explain;

  static HealthVisibility fromApi(String v) => values.firstWhere((x) => x.api == v, orElse: () => onlyMe);
}

const genotypes = ['AA', 'AS', 'AC', 'SS', 'SC', 'CC'];
const bloodGroups = ['O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-'];

class HealthRecord {
  HealthRecord({
    required this.id,
    required this.category,
    required this.name,
    this.details,
    this.sinceYear,
    required this.hereditary,
    required this.visibility,
    this.createdByName,
    required this.canEdit,
    required this.version,
  });

  final String id;
  final HealthCategory category;
  final String name;
  final String? details;
  final int? sinceYear;
  final bool hereditary;
  final HealthVisibility visibility;
  final String? createdByName;
  final bool canEdit;
  final int version;

  factory HealthRecord.fromJson(Map<String, dynamic> j) => HealthRecord(
        id: j['id'] as String,
        category: HealthCategory.fromApi(j['category'] as String),
        name: j['name'] as String,
        details: j['details'] as String?,
        sinceYear: j['sinceYear'] as int?,
        hereditary: j['hereditary'] as bool? ?? false,
        visibility: HealthVisibility.fromApi(j['visibility'] as String),
        createdByName: j['createdByName'] as String?,
        canEdit: j['canEdit'] as bool? ?? false,
        version: j['version'] as int? ?? 0,
      );
}

class HealthPattern {
  HealthPattern(this.condition, this.relatives);
  final String condition;

  /// (personId, name, relation) e.g. ("a0…01", "Pa Adewale", "grandfather")
  final List<({String personId, String name, String relation})> relatives;

  factory HealthPattern.fromJson(Map<String, dynamic> j) => HealthPattern(
        j['condition'] as String,
        [
          for (final r in (j['relatives'] as List).cast<Map<String, dynamic>>())
            (personId: r['personId'] as String, name: r['name'] as String, relation: r['relation'] as String),
        ],
      );
}

class CoupleGenotype {
  CoupleGenotype(this.spouseId, this.spouseName, this.spouseGenotype, this.childOdds, this.sickleCellPercent);
  final String spouseId;
  final String spouseName;
  final String spouseGenotype;
  final Map<String, int> childOdds; // in display order: AA, AS, AC, SS, SC, CC
  final int sickleCellPercent;

  factory CoupleGenotype.fromJson(Map<String, dynamic> j) => CoupleGenotype(
        j['spouseId'] as String,
        j['spouseName'] as String,
        j['spouseGenotype'] as String,
        (j['childOdds'] as Map<String, dynamic>).map((k, v) => MapEntry(k, (v as num).toInt())),
        (j['sickleCellPercent'] as num).toInt(),
      );
}

class HealthSummary {
  HealthSummary({
    required this.personId,
    required this.personName,
    required this.isMe,
    required this.claimed,
    required this.canAdd,
    this.genotype,
    this.bloodGroup,
    required this.records,
    required this.patterns,
    required this.couples,
  });

  final String personId;
  final String personName;
  final bool isMe;
  final bool claimed;
  final bool canAdd;
  final String? genotype;
  final String? bloodGroup;
  final List<HealthRecord> records;
  final List<HealthPattern> patterns;
  final List<CoupleGenotype> couples;

  HealthRecord? single(HealthCategory c) {
    for (final r in records) {
      if (r.category == c) return r;
    }
    return null;
  }

  factory HealthSummary.fromJson(Map<String, dynamic> j) => HealthSummary(
        personId: j['personId'] as String,
        personName: j['personName'] as String,
        isMe: j['isMe'] as bool? ?? false,
        claimed: j['claimed'] as bool? ?? false,
        canAdd: j['canAdd'] as bool? ?? false,
        genotype: j['genotype'] as String?,
        bloodGroup: j['bloodGroup'] as String?,
        records: (j['records'] as List).map((x) => HealthRecord.fromJson(x as Map<String, dynamic>)).toList(),
        patterns: (j['patterns'] as List).map((x) => HealthPattern.fromJson(x as Map<String, dynamic>)).toList(),
        couples: (j['couples'] as List).map((x) => CoupleGenotype.fromJson(x as Map<String, dynamic>)).toList(),
      );
}

// ---------------------------------------------------------------- GEDCOM

class GedcomImportResult {
  GedcomImportResult({
    required this.dryRun,
    required this.people,
    required this.parentLinks,
    required this.marriages,
    required this.alreadyInFamily,
    required this.sample,
    required this.warnings,
    required this.moreWarnings,
  });

  final bool dryRun;
  final int people;
  final int parentLinks;
  final int marriages;
  final int alreadyInFamily;
  final List<String> sample;
  final List<String> warnings;
  final int moreWarnings;

  factory GedcomImportResult.fromJson(Map<String, dynamic> j) => GedcomImportResult(
        dryRun: j['dryRun'] as bool,
        people: j['people'] as int,
        parentLinks: j['parentLinks'] as int,
        marriages: j['marriages'] as int,
        alreadyInFamily: j['alreadyInFamily'] as int,
        sample: (j['sample'] as List).cast<String>(),
        warnings: (j['warnings'] as List).cast<String>(),
        moreWarnings: j['moreWarnings'] as int? ?? 0,
      );
}

// ---------------------------------------------------------------- migration map

class MapPlace {
  MapPlace(this.key, this.label, this.lat, this.lng, this.roots, this.born, this.livesNow);
  final String key;
  final String label;
  final double lat;
  final double lng;
  final int roots;
  final int born;
  final int livesNow;

  int get total => roots + born + livesNow;

  factory MapPlace.fromJson(Map<String, dynamic> j) {
    final p = j['point'] as Map<String, dynamic>;
    return MapPlace(p['key'] as String, p['label'] as String, (p['lat'] as num).toDouble(), (p['lng'] as num).toDouble(),
        j['roots'] as int, j['born'] as int, j['livesNow'] as int);
  }
}

/// ROOTS (hometown) → BORN → LIVES (residence now).
class JourneyStop {
  JourneyStop(this.stop, this.placeKey);
  final String stop;
  final String placeKey;
}

class Journey {
  Journey(this.personId, this.name, this.generation, this.living, this.stops);
  final String personId;
  final String name;
  final int generation;
  final bool living;
  final List<JourneyStop> stops;

  factory Journey.fromJson(Map<String, dynamic> j) => Journey(
        j['personId'] as String,
        j['name'] as String,
        j['generation'] as int,
        j['living'] as bool,
        [
          for (final s in (j['stops'] as List).cast<Map<String, dynamic>>())
            JourneyStop(s['stop'] as String, s['placeKey'] as String),
        ],
      );
}

class MapRoute {
  MapRoute(this.fromKey, this.toKey, this.people, this.generations);
  final String fromKey;
  final String toKey;
  final int people;
  final List<int> generations;

  factory MapRoute.fromJson(Map<String, dynamic> j) => MapRoute(
      j['fromKey'] as String, j['toKey'] as String, j['people'] as int, (j['generations'] as List).cast<int>());
}

class FamilyMap {
  FamilyMap(this.places, this.journeys, this.routes, this.pending, this.notFound, this.peopleWithoutPlaces);
  final List<MapPlace> places;
  final List<Journey> journeys;
  final List<MapRoute> routes;
  final List<String> pending;
  final List<String> notFound;
  final int peopleWithoutPlaces;

  late final Map<String, MapPlace> byKey = {for (final p in places) p.key: p};

  int get maxGeneration => journeys.fold(1, (m, j) => j.generation > m ? j.generation : m);

  factory FamilyMap.fromJson(Map<String, dynamic> j) => FamilyMap(
        (j['places'] as List).map((x) => MapPlace.fromJson(x as Map<String, dynamic>)).toList(),
        (j['journeys'] as List).map((x) => Journey.fromJson(x as Map<String, dynamic>)).toList(),
        (j['routes'] as List).map((x) => MapRoute.fromJson(x as Map<String, dynamic>)).toList(),
        (j['pending'] as List).cast<String>(),
        (j['notFound'] as List).cast<String>(),
        j['peopleWithoutPlaces'] as int? ?? 0,
      );
}
