import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

/// A gentle curve from [a] to [b] (a quadratic Bézier), so journeys read as moves rather than
/// straight edges, and two people making the same move in opposite directions don't overlap.
/// [bend] is the bulge as a share of the distance; the curve always bulges to the left of travel.
List<LatLng> arc(LatLng a, LatLng b, {int segments = 32, double bend = 0.18}) {
  final dx = b.longitude - a.longitude, dy = b.latitude - a.latitude;
  final mid = LatLng((a.latitude + b.latitude) / 2, (a.longitude + b.longitude) / 2);
  // Perpendicular to the direction of travel (rotate by 90°), scaled by the distance.
  final control = LatLng(
    (mid.latitude + dx * bend).clamp(-85.0, 85.0),
    mid.longitude - dy * bend,
  );
  return [
    for (var i = 0; i <= segments; i++)
      () {
        final t = i / segments, u = 1 - t;
        return LatLng(
          u * u * a.latitude + 2 * u * t * control.latitude + t * t * b.latitude,
          u * u * a.longitude + 2 * u * t * control.longitude + t * t * b.longitude,
        );
      }(),
  ];
}

/// A colour index per generation: earlier generations warm (ochre), later ones cool (indigo/teal).
const generationColours = [0xFFB5651D, 0xFFE0A63A, 0xFF3E8E5E, 0xFF2F7D9A, 0xFF3E5BA9, 0xFF7A4FA3];

int generationColour(int generation) => generationColours[math.max(0, generation - 1) % generationColours.length];
