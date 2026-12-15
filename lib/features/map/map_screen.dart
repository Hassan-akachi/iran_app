import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../person/person_page_screen.dart';
import 'arcs.dart';
import '../../l10n/l10n.dart';

/// The family migration map: roots → born → lives now, for everyone, as arcs coloured by
/// generation. A slider (or ▶) reveals the family spreading one generation at a time.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key, required this.family});

  final MyFamily family;

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  int? _upTo; // show generations 1.._upTo (null = all)
  Timer? _player;
  String? _selectedPlace;

  @override
  void dispose() {
    _player?.cancel();
    super.dispose();
  }

  void _play(int maxGen) {
    _player?.cancel();
    setState(() => _upTo = 1);
    _player = Timer.periodic(const Duration(milliseconds: 1600), (t) {
      if (!mounted) return t.cancel();
      if ((_upTo ?? maxGen) >= maxGen) {
        t.cancel();
        setState(() => _player = null);
        return;
      }
      setState(() => _upTo = (_upTo ?? 0) + 1);
    });
  }

  void _stop() {
    _player?.cancel();
    setState(() => _player = null);
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(familyMapProvider(widget.family.id));
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('$e', textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(onPressed: () => ref.invalidate(familyMapProvider(widget.family.id)), child: Text(context.l10n.tryAgain)),
        ]),
      ),
      data: (m) => m.places.isEmpty ? _empty(m) : _map(context, m),
    );
  }

  Widget _empty(FamilyMap m) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.public, size: 56, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            Text(context.l10n.mapTitle, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              m.pending.isNotEmpty
                  ? context.l10n.mapLocating(m.pending.length, m.pending.take(3).join(', '))
                  : context.l10n.mapEmpty,
              textAlign: TextAlign.center,
              style: const TextStyle(color: IranColors.muted, height: 1.4),
            ),
            if (m.pending.isNotEmpty) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => ref.invalidate(familyMapProvider(widget.family.id)),
                icon: const Icon(Icons.refresh),
                label: Text(context.l10n.checkAgain),
              ),
            ],
          ]),
        ),
      );

  Widget _map(BuildContext context, FamilyMap m) {
    final maxGen = m.maxGeneration;
    final upTo = _upTo ?? maxGen;
    final shown = m.journeys.where((j) => j.generation <= upTo).toList();
    final dark = Theme.of(context).brightness == Brightness.dark;
    final points = [for (final p in m.places) LatLng(p.lat, p.lng)];

    // Places in use by the journeys shown, with who is there.
    final usedKeys = {for (final j in shown) for (final s in j.stops) s.placeKey};

    final lines = <Polyline>[
      for (final j in shown)
        for (var i = 1; i < j.stops.length; i++)
          if (m.byKey[j.stops[i - 1].placeKey] != null && m.byKey[j.stops[i].placeKey] != null)
            Polyline(
              points: arc(
                LatLng(m.byKey[j.stops[i - 1].placeKey]!.lat, m.byKey[j.stops[i - 1].placeKey]!.lng),
                LatLng(m.byKey[j.stops[i].placeKey]!.lat, m.byKey[j.stops[i].placeKey]!.lng),
              ),
              color: Color(generationColour(j.generation)).withValues(alpha: j.generation == upTo ? 0.95 : 0.55),
              strokeWidth: j.generation == upTo ? 3.5 : 2.2,
            ),
    ];

    final markers = <Marker>[
      for (final p in m.places.where((p) => usedKeys.contains(p.key)))
        Marker(
          point: LatLng(p.lat, p.lng),
          width: 44,
          height: 44,
          child: GestureDetector(
            onTap: () => setState(() => _selectedPlace = p.key),
            child: Tooltip(
              message: p.label,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: p.key == _selectedPlace ? IranColors.ochre : Theme.of(context).colorScheme.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: const [BoxShadow(blurRadius: 4, color: Colors.black26)],
                ),
                child: Text('${_peopleAt(shown, p.key).length}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
              ),
            ),
          ),
        ),
    ];

    final map = FlutterMap(
      options: MapOptions(
        initialCameraFit: points.length == 1
            ? null
            : CameraFit.bounds(bounds: LatLngBounds.fromPoints(points), padding: const EdgeInsets.all(56)),
        initialCenter: points.first,
        initialZoom: points.length == 1 ? 8 : 3,
        minZoom: 2,
        maxZoom: 14,
        onTap: (_, __) => setState(() => _selectedPlace = null),
      ),
      children: [
        // OpenStreetMap tiles in both themes: free, no API key. (CARTO's basemaps now need a key,
        // which showed as "API KEY REQUIRED" tiles.) Dark mode darkens the same tiles on the device.
        // Swap in a keyed provider (MapTiler, Stadia) with --dart-define=MAP_TILES=... for heavy use.
        TileLayer(
          urlTemplate: const String.fromEnvironment('MAP_TILES',
              defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'),
          userAgentPackageName: 'app.iran.family',
          tileBuilder: dark ? darkModeTileBuilder : null,
        ),
        PolylineLayer(polylines: lines),
        MarkerLayer(markers: markers),
        RichAttributionWidget(attributions: [
          TextSourceAttribution('OpenStreetMap contributors',
              onTap: () => launchUrl(Uri.parse('https://openstreetmap.org/copyright'))),
        ]),
      ],
    );

    final wide = MediaQuery.sizeOf(context).width >= 900;
    final panel = _Panel(
      family: widget.family,
      map: m,
      shown: shown,
      upTo: upTo,
      maxGen: maxGen,
      playing: _player != null,
      selectedPlace: _selectedPlace,
      onGeneration: (g) {
        _stop();
        setState(() => _upTo = g);
      },
      onPlay: () => _player != null ? _stop() : _play(maxGen),
      onClosePlace: () => setState(() => _selectedPlace = null),
      peopleAt: (key) => _peopleAt(shown, key),
    );

    if (wide) {
      return Row(children: [
        Expanded(child: map),
        const VerticalDivider(width: 1),
        SizedBox(width: 380, child: panel),
      ]);
    }
    return Stack(children: [
      Positioned.fill(child: map),
      DraggableScrollableSheet(
        initialChildSize: 0.3,
        minChildSize: 0.14,
        maxChildSize: 0.8,
        builder: (context, scroll) => Material(
          elevation: 8,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
          color: Theme.of(context).colorScheme.surface,
          child: PrimaryScrollController(controller: scroll, child: panel),
        ),
      ),
    ]);
  }

  static List<(Journey, String)> _peopleAt(List<Journey> shown, String key) => [
        for (final j in shown)
          for (final s in j.stops)
            if (s.placeKey == key) (j, s.stop),
      ];
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.family,
    required this.map,
    required this.shown,
    required this.upTo,
    required this.maxGen,
    required this.playing,
    required this.selectedPlace,
    required this.onGeneration,
    required this.onPlay,
    required this.onClosePlace,
    required this.peopleAt,
  });

  final MyFamily family;
  final FamilyMap map;
  final List<Journey> shown;
  final int upTo;
  final int maxGen;
  final bool playing;
  final String? selectedPlace;
  final ValueChanged<int> onGeneration;
  final VoidCallback onPlay;
  final VoidCallback onClosePlace;
  final List<(Journey, String)> Function(String key) peopleAt;


  @override
  Widget build(BuildContext context) {
    final place = selectedPlace == null ? null : map.byKey[selectedPlace];
    final routes = map.routes.where((r) => r.generations.any((g) => g <= upTo)).toList();
    final countries = {for (final j in shown) for (final s in j.stops) map.byKey[s.placeKey]?.label.split(', ').last}
      ..remove(null);

    return ListView(
      primary: true,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Center(
          child: Container(
            width: 36,
            height: 4,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(color: IranColors.muted.withValues(alpha: 0.4), borderRadius: BorderRadius.circular(2)),
          ),
        ),
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(context.l10n.howSpread(family.name), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
              Text('${shown.length} people · ${countries.length} ${countries.length == 1 ? 'country' : 'countries'}',
                  style: const TextStyle(color: IranColors.muted)),
            ]),
          ),
          if (maxGen > 1)
            IconButton.filledTonal(
              tooltip: playing ? context.l10n.stop : context.l10n.playGenerations,
              onPressed: onPlay,
              icon: Icon(playing ? Icons.stop : Icons.play_arrow),
            ),
        ]),
        if (maxGen > 1) ...[
          const SizedBox(height: 8),
          Text(upTo == maxGen ? context.l10n.allGenerations : context.l10n.upToGeneration(upTo),
              style: const TextStyle(fontWeight: FontWeight.w600)),
          Slider(
            value: upTo.toDouble(),
            min: 1,
            max: maxGen.toDouble(),
            divisions: maxGen - 1,
            label: '$upTo',
            onChanged: (v) => onGeneration(v.round()),
          ),
          Wrap(spacing: 10, runSpacing: 4, children: [
            for (var g = 1; g <= maxGen; g++)
              Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 14, height: 4, color: Color(generationColour(g))),
                const SizedBox(width: 4),
                Text(context.l10n.genShort(g), style: const TextStyle(fontSize: 12, color: IranColors.muted)),
              ]),
          ]),
        ],
        if (place != null) ...[
          const Divider(height: 28),
          Row(children: [
            const Icon(Icons.place_outlined, color: IranColors.ochreText),
            const SizedBox(width: 6),
            Expanded(child: Text(place.label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16))),
            IconButton(tooltip: context.l10n.close, onPressed: onClosePlace, icon: const Icon(Icons.close)),
          ]),
          for (final (j, stop) in peopleAt(place.key))
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(radius: 6, backgroundColor: Color(generationColour(j.generation))),
              title: Text(j.name),
              subtitle: Text(switch (stop) {
                'ROOTS' => context.l10n.familyRoots,
                'BORN' => context.l10n.bornHere,
                _ => j.living ? context.l10n.livesHere : context.l10n.lastLivedHere,
              }),
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => PersonPageScreen(family: family, personId: j.personId))),
            ),
        ],
        const Divider(height: 28),
        Text(context.l10n.moves, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        if (routes.isEmpty)
          Text(context.l10n.noMoves, style: const TextStyle(color: IranColors.muted)),
        for (final r in routes.take(12))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(children: [
              Expanded(
                child: Text(
                  '${_town(map.byKey[r.fromKey]?.label ?? r.fromKey)}  →  ${_town(map.byKey[r.toKey]?.label ?? r.toKey)}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Text(context.l10n.nPeople(r.people), style: const TextStyle(color: IranColors.muted)),
            ]),
          ),
        if (map.pending.isNotEmpty || map.notFound.isNotEmpty) const Divider(height: 28),
        if (map.pending.isNotEmpty)
          Text(context.l10n.stillLocating(map.pending.join(', ')),
              style: const TextStyle(color: IranColors.muted, fontSize: 12)),
        if (map.notFound.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(context.l10n.couldntFind(map.notFound.join(', ')),
                style: const TextStyle(color: IranColors.ochreText, fontSize: 12)),
          ),
        if (map.peopleWithoutPlaces > 0)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text('${map.peopleWithoutPlaces} ${map.peopleWithoutPlaces == 1 ? 'person has' : 'people have'} no places yet.',
                style: const TextStyle(color: IranColors.muted, fontSize: 12)),
          ),
      ],
    );
  }

  static String _town(String label) => label.split(', ').first;
}
