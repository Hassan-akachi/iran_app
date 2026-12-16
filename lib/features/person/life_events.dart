import '../../data/models.dart';

/// What kind of moment a timeline entry is.
enum LifeEventKind { born, married, divorced, childBorn, adopted, grandchildBorn, loss, memory, died }

/// One entry on a person's life timeline.
class LifeEvent {
  const LifeEvent({required this.kind, required this.title, this.date, this.detail, this.memory, this.otherPersonId});

  final LifeEventKind kind;
  final String title;

  /// Null for undated memories (they go in an "Undated" group at the end).
  final DateTime? date;
  final String? detail;
  final Memory? memory;

  /// The relative the event is about (tap to open their page).
  final String? otherPersonId;
}

/// Builds a person's life story from the tree and their memories. Pure, so it can be unit tested.
///
///   born → married → children (and grandchildren) born → parents/spouse/children lost → memories → died
///
/// Events after the person's death are left out (a grandchild born later isn't part of *their* life),
/// except memories, which people add about them at any time.
List<LifeEvent> buildLifeEvents(FamilyGraphData g, Person p, List<Memory> memories, {LifeWords words = const LifeWords()}) {
  final out = <LifeEvent>[];
  final first = p.preferredName ?? p.firstName;
  final end = p.deathDate;
  bool inLife(DateTime? d) => d != null && (p.birthDate == null || !d.isBefore(p.birthDate!)) && (end == null || !d.isAfter(end));

  if (p.birthDate != null) {
    out.add(LifeEvent(
      kind: LifeEventKind.born,
      title: words.born(first),
      date: p.birthDate,
      detail: p.placeOfBirth,
    ));
  }

  for (final r in g.relationships) {
    if (r.isParent || (r.from != p.id && r.to != p.id)) continue;
    final other = g.byId[r.from == p.id ? r.to : r.from];
    if (other == null) continue;
    if (r.startDate != null) {
      out.add(LifeEvent(
        kind: LifeEventKind.married,
        title: words.married(other.displayName),
        date: r.startDate,
        otherPersonId: other.id,
      ));
    }
    if (r.endedByChoice && r.endDate != null) {
      out.add(LifeEvent(
        kind: LifeEventKind.divorced,
        title: words.divorced(r.endReason!, other.displayName),
        date: r.endDate,
        otherPersonId: other.id,
      ));
    }
  }

  for (final child in g.childrenOf(p.id)) {
    final kind = g.parentKindOf(p.id, child.id);
    if (kind != 'BIRTH') {
      // An adopted or fostered child joins the timeline on the day they came, if it's known.
      final came = g.parentLink(p.id, child.id)?.startDate;
      if (inLife(came)) {
        out.add(LifeEvent(
          kind: LifeEventKind.adopted,
          title: words.adopted(kind, child.displayName),
          date: came,
          otherPersonId: child.id,
        ));
      }
    } else if (inLife(child.birthDate)) {
      out.add(LifeEvent(
        kind: LifeEventKind.childBorn,
        title: words.childBorn(child.gender, child.displayName),
        date: child.birthDate,
        otherPersonId: child.id,
      ));
    }
    for (final grandchild in g.childrenOf(child.id)) {
      if (inLife(grandchild.birthDate)) {
        out.add(LifeEvent(
          kind: LifeEventKind.grandchildBorn,
          title: words.grandchildBorn(grandchild.gender, grandchild.displayName),
          date: grandchild.birthDate,
          otherPersonId: grandchild.id,
        ));
      }
    }
  }

  // Losses within their lifetime: parents, spouses, children.
  for (final (rel, people) in [
    ('parent', g.parentsOf(p.id)),
    ('spouse', g.spousesOf(p.id)),
    ('child', g.childrenOf(p.id)),
  ]) {
    for (final other in people) {
      if (!inLife(other.deathDate)) continue;
      // An ex-wife who died after the divorce is a former wife on this timeline.
      final m = rel == 'spouse' ? g.marriage(p.id, other.id) : null;
      final former = m != null && m.endedByChoice && (m.endDate == null || m.endDate!.isBefore(other.deathDate!));
      out.add(LifeEvent(
        kind: LifeEventKind.loss,
        title: words.lost(former ? 'formerSpouse' : rel, other.gender, other.displayName),
        date: other.deathDate,
        otherPersonId: other.id,
      ));
    }
  }

  for (final m in memories) {
    out.add(LifeEvent(kind: LifeEventKind.memory, title: m.title, date: m.memoryDate, detail: m.place, memory: m));
  }

  if (p.deathDate != null) {
    out.add(LifeEvent(kind: LifeEventKind.died, title: words.died(first), date: p.deathDate));
  }

  // Oldest first; on the same day the life event comes before memories of it. Undated last.
  out.sort((a, b) {
    if (a.date == null && b.date == null) return 0;
    if (a.date == null) return 1;
    if (b.date == null) return -1;
    final byDate = a.date!.compareTo(b.date!);
    return byDate != 0 ? byDate : a.kind.index.compareTo(b.kind.index);
  });
  return out;
}

/// "age 34" at [when], or null if the birth date is unknown or [when] is before it.
int? ageAt(Person p, DateTime when) {
  final b = p.birthDate;
  if (b == null || when.isBefore(b)) return null;
  var age = when.year - b.year;
  if (when.month < b.month || (when.month == b.month && when.day < b.day)) age--;
  return age;
}

String _word(String gender, String m, String f, String n) => gender == 'MALE' ? m : gender == 'FEMALE' ? f : n;

/// The sentences on the timeline. English here; the app passes a translated version.
class LifeWords {
  const LifeWords();

  String born(String name) => '$name was born';
  String married(String name) => 'Married $name';
  /// [reason]: DIVORCED or SEPARATED.
  String divorced(String reason, String name) => '${reason == 'SEPARATED' ? 'Separated from' : 'Divorced from'} $name';
  /// [kind]: ADOPTIVE or FOSTER.
  String adopted(String kind, String name) => '${kind == 'FOSTER' ? 'Took in' : 'Adopted'} $name';
  String childBorn(String gender, String name) => '${_word(gender, 'Son', 'Daughter', 'Child')} $name was born';
  String grandchildBorn(String gender, String name) =>
      '${_word(gender, 'Grandson', 'Granddaughter', 'Grandchild')} $name was born';

  /// [rel]: 'parent', 'spouse', 'formerSpouse' or 'child'.
  String lost(String rel, String gender, String name) => '${switch (rel) {
        'parent' => _word(gender, 'Father', 'Mother', 'Parent'),
        'spouse' => _word(gender, 'Husband', 'Wife', 'Spouse'),
        'formerSpouse' => _word(gender, 'Former husband', 'Former wife', 'Former spouse'),
        _ => _word(gender, 'Son', 'Daughter', 'Child'),
      }} $name passed away';
  String died(String name) => '$name passed away';
}
