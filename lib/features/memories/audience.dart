/// Who may see a memory: the choice the writer makes, kept apart from who is tagged.
/// Pure Dart (no widgets), so the rules are unit tested in test/memory_audience_test.dart.
/// The server enforces the same rules; this only helps the screen explain them.
library;

enum AudienceType {
  family('FAMILY'),
  nuclear('NUCLEAR'),
  extended('EXTENDED'),
  people('PEOPLE');

  const AudienceType(this.api);

  /// The value the API stores.
  final String api;

  static AudienceType fromApi(String? v) =>
      AudienceType.values.firstWhere((t) => t.api == v, orElse: () => AudienceType.family);

  /// NUCLEAR and EXTENDED are worked out from one person's place on the tree.
  bool get hasAnchor => this == nuclear || this == extended;
}

/// Why the choice can't be saved yet, or null when it's fine.
enum AudienceProblem { noViewers, noAnchor }

class AudienceChoice {
  const AudienceChoice({this.type = AudienceType.family, this.anchorPersonId, this.viewerPersonIds = const {}});

  final AudienceType type;

  /// Whose household (NUCLEAR / EXTENDED). Null = the writer's own profile, which the server fills in.
  final String? anchorPersonId;

  /// The chosen people (PEOPLE).
  final Set<String> viewerPersonIds;

  AudienceChoice copyWith({AudienceType? type, String? anchorPersonId, Set<String>? viewerPersonIds}) => AudienceChoice(
        type: type ?? this.type,
        anchorPersonId: anchorPersonId ?? this.anchorPersonId,
        viewerPersonIds: viewerPersonIds ?? this.viewerPersonIds,
      );

  /// [myPersonId] is the writer's own profile on the tree (null if they haven't claimed one).
  AudienceProblem? problem({String? myPersonId}) {
    if (type == AudienceType.people && viewerPersonIds.isEmpty) return AudienceProblem.noViewers;
    if (type.hasAnchor && anchorPersonId == null && myPersonId == null) return AudienceProblem.noAnchor;
    return null;
  }

  /// The fields the API expects, on create and on PUT /memories/{id}/audience.
  Map<String, dynamic> toJson() => {
        'audience': type.api,
        if (type.hasAnchor && anchorPersonId != null) 'audienceAnchorId': anchorPersonId,
        if (type == AudienceType.people) 'viewerPersonIds': viewerPersonIds.toList(),
      };

  /// The choice a saved memory has now, to start editing from.
  static AudienceChoice of({required String audience, String? anchorPersonId, List<String> viewerPersonIds = const []}) =>
      AudienceChoice(
        type: AudienceType.fromApi(audience),
        anchorPersonId: anchorPersonId,
        viewerPersonIds: viewerPersonIds.toSet(),
      );
}
