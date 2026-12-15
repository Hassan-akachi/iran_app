import 'package:flutter_test/flutter_test.dart';
import 'package:iran_app/data/models.dart';
import 'package:iran_app/features/map/arcs.dart';
import 'package:latlong2/latlong.dart';

void main() {
  test('an arc starts and ends on the places and bulges off the straight line', () {
    final ogbomoso = const LatLng(8.1337, 4.2401), lagos = const LatLng(6.5244, 3.3792);
    final pts = arc(ogbomoso, lagos, segments: 20);
    expect(pts.length, 21);
    expect(pts.first.latitude, closeTo(ogbomoso.latitude, 1e-9));
    expect(pts.last.longitude, closeTo(lagos.longitude, 1e-9));
    final mid = pts[10];
    final straight = LatLng((ogbomoso.latitude + lagos.latitude) / 2, (ogbomoso.longitude + lagos.longitude) / 2);
    expect((mid.latitude - straight.latitude).abs() + (mid.longitude - straight.longitude).abs(), greaterThan(0.05));
  });

  test('opposite moves bulge to opposite sides, so they do not overlap', () {
    final a = const LatLng(6.5, 3.4), b = const LatLng(51.5, -0.1);
    expect(arc(a, b)[16].longitude, isNot(closeTo(arc(b, a)[16].longitude, 0.5)));
  });

  test('generation colours wrap around', () {
    expect(generationColour(1), generationColours[0]);
    expect(generationColour(generationColours.length + 1), generationColours[0]);
  });

  test('map JSON parses', () {
    final m = FamilyMap.fromJson({
      'places': [
        {'point': {'key': 'ogbomoso', 'label': 'Ogbomoso, Nigeria', 'lat': 8.13, 'lng': 4.24}, 'roots': 3, 'born': 2, 'livesNow': 1},
      ],
      'journeys': [
        {'personId': 'p', 'name': 'Tolu', 'generation': 3, 'living': true,
         'stops': [{'stop': 'ROOTS', 'placeKey': 'ogbomoso'}]},
      ],
      'routes': [],
      'pending': ['Port Harcourt'],
      'notFound': [],
      'peopleWithoutPlaces': 1,
    });
    expect(m.byKey['ogbomoso']!.total, 6);
    expect(m.maxGeneration, 3);
  });
}
