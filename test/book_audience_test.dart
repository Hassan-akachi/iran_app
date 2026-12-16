import 'package:flutter_test/flutter_test.dart';
import 'package:iran_app/data/models.dart';
import 'package:iran_app/features/book/book_plan.dart';

import 'complex_family_test.dart' show compound;

Memory memory(String id, {String audience = 'FAMILY', String? anchor, List<String> viewers = const [], List<String> about = const []}) =>
    Memory(
      id: id,
      scope: about.isEmpty ? 'FAMILY' : 'PERSONAL',
      title: id,
      personIds: about,
      media: const [],
      canEdit: false,
      audience: audience,
      audienceAnchorId: anchor,
      viewerPersonIds: viewers,
    );

void main() {
  final g = compound();

  group('who a family book is for', () {
    test('a book for the whole family has only whole-family memories', () {
      expect(memoryFitsReaders(memory('reunion'), null, const {}), isTrue);
      expect(memoryFitsReaders(memory('secret', audience: 'PEOPLE', viewers: ['femi']), null, const {}), isFalse);
      expect(memoryFitsReaders(memory('home', audience: 'NUCLEAR', anchor: 'femi'), null, const {}), isFalse);
    });

    test('a private memory goes in only if EVERY reader may see it', () {
      final readers = {'femi', 'ngozi', 'dayo', 'toyin'};
      final groups = {
        groupKey('NUCLEAR', 'femi'): {'femi', 'ngozi', 'dayo', 'toyin'},
        groupKey('NUCLEAR', 'pa'): {'pa', 'abike', 'segun', 'femi'},
      };
      // Femi's own household memory: all four readers are in it.
      expect(memoryFitsReaders(memory('home', audience: 'NUCLEAR', anchor: 'femi'), readers, groups), isTrue);
      // Pa's household memory: Ngozi, Dayo and Toyin can't see it, so it stays out.
      expect(memoryFitsReaders(memory('pa home', audience: 'NUCLEAR', anchor: 'pa'), readers, groups), isFalse);
      // Shared with Femi and Ngozi only: the children can't see it.
      expect(memoryFitsReaders(memory('anniv', audience: 'PEOPLE', viewers: ['femi', 'ngozi']), readers, groups), isFalse);
      // An unknown household (the request failed) leaves the memory out: fail closed.
      expect(memoryFitsReaders(memory('x', audience: 'EXTENDED', anchor: 'segun'), readers, groups), isFalse);
    });

    test('a household or custom book covers only its people; the tree is cut to match', () {
      const household = BookOptions(audience: BookAudience.nuclear, anchorPersonId: 'femi');
      final only = bookPeople(g, household, group: {'femi', 'ngozi', 'dayo', 'toyin'})!;
      final small = onlyPeople(g, only);
      expect(small.people.map((p) => p.id), unorderedEquals(['femi', 'ngozi', 'dayo', 'toyin']));
      // Only links between people in the book: Femi's parents are not drawn.
      expect(small.relationships.every((r) => only.contains(r.from) && only.contains(r.to)), isTrue);
      expect(small.parentsOf('femi'), isEmpty);

      // The whole family and specific-people books keep the whole tree.
      expect(bookPeople(g, const BookOptions()), isNull);
      expect(bookPeople(g, const BookOptions(audience: BookAudience.people, chosenPeople: {'segun'})), isNull);
    });

    test('a branch is someone, their descendants and the spouses who married in', () {
      expect(branch(g, 'femi'), unorderedEquals(['femi', 'ngozi', 'dayo', 'toyin']));
      const custom = BookOptions(audience: BookAudience.custom, branchOf: 'femi', chosenPeople: {'abike'});
      expect(bookPeople(g, custom), unorderedEquals(['femi', 'ngozi', 'dayo', 'toyin', 'abike']));
      // A custom book may be handed to anyone, so it keeps only whole-family memories.
      expect(bookReaders(custom), isNull);
    });

    test('a connection book holds only the people that link the chosen ones, and whole-family memories', () {
      const link = BookOptions(audience: BookAudience.connection, chosenPeople: {'dayo', 'deji'});
      expect(bookPeople(g, link), {'dayo', 'femi', 'pa', 'deji'});
      expect(bookReaders(link), isNull); // so a private memory never goes in
    });

    test('the plan of a household book has chapters only for the household', () {
      final small = onlyPeople(g, {'femi', 'ngozi', 'dayo', 'toyin'});
      final plan = BookPlan.build(small, [memory('dayo graduates', about: ['dayo']), memory('pa', about: ['pa'])],
          const BookOptions(scope: BookScope.everyone));
      expect(plan.chapters.map((c) => c.person.id), unorderedEquals(['femi', 'ngozi', 'dayo', 'toyin']));
      expect(plan.chapters.firstWhere((c) => c.person.id == 'dayo').memories.map((m) => m.id), ['dayo graduates']);
    });
  });
}
