import 'package:flutter_test/flutter_test.dart';
import 'package:iran_app/data/models.dart';
import 'package:iran_app/features/memories/audience.dart';

void main() {
  group('who can see a memory', () {
    test('a new memory is shared with the whole family unless the writer chooses otherwise', () {
      const c = AudienceChoice();
      expect(c.type, AudienceType.family);
      expect(c.problem(), isNull);
      expect(c.toJson(), {'audience': 'FAMILY'});
    });

    test('specific people needs at least one person', () {
      const none = AudienceChoice(type: AudienceType.people);
      expect(none.problem(myPersonId: 'me'), AudienceProblem.noViewers);
      final two = none.copyWith(viewerPersonIds: {'mama', 'segun'});
      expect(two.problem(), isNull);
      expect(two.toJson()['viewerPersonIds'], containsAll(['mama', 'segun']));
      expect(two.toJson().containsKey('audienceAnchorId'), isFalse);
    });

    test('a household needs to know whose: mine by default, or the one picked', () {
      const mine = AudienceChoice(type: AudienceType.nuclear);
      // Writer has claimed a profile: the server fills in their own household.
      expect(mine.problem(myPersonId: 'pa'), isNull);
      expect(mine.toJson(), {'audience': 'NUCLEAR'});
      // Writer hasn't said who they are on the tree: they must pick someone.
      expect(mine.problem(), AudienceProblem.noAnchor);
      final mamas = mine.copyWith(type: AudienceType.extended, anchorPersonId: 'mama');
      expect(mamas.problem(), isNull);
      expect(mamas.toJson(), {'audience': 'EXTENDED', 'audienceAnchorId': 'mama'});
    });

    test('a saved memory reads back its audience, apart from its tags', () {
      final m = Memory.fromJson({
        'id': 'm1',
        'scope': 'PERSONAL',
        'title': "Segun's surprise",
        'personIds': ['segun'],
        'media': [],
        'canEdit': true,
        'audience': 'PEOPLE',
        'viewerPersonIds': ['mama'],
        'canChangeAudience': true,
      });
      expect(m.personIds, ['segun']); // who it's about
      expect(m.viewerPersonIds, ['mama']); // who may see it
      final c = AudienceChoice.of(audience: m.audience, viewerPersonIds: m.viewerPersonIds);
      expect(c.type, AudienceType.people);
      expect(c.viewerPersonIds, {'mama'});
    });

    test('older servers without an audience read as the whole family', () {
      final m = Memory.fromJson({'id': 'm', 'scope': 'FAMILY', 'title': 't', 'personIds': [], 'media': [], 'canEdit': false});
      expect(m.audience, 'FAMILY');
      expect(m.canChangeAudience, isFalse);
    });
  });
}
