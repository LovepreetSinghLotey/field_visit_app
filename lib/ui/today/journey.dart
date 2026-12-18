import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

import '../../models/visit.dart';
import '../../services/history.dart';
import '../../core/theme/theme.dart';

class JourneyView extends StatefulWidget {
  const JourneyView(this.visits, {super.key});
  final List<Visit> visits;
  @override
  State<JourneyView> createState() => _JourneyViewState();
}

class _JourneyViewState extends State<JourneyView> {
  bool offline = false;
  Color color(Visit visit) => switch (visit.outcome) {
    'Order placed' => pine,
    'Follow up' => const Color(0xffa24312),
    'No order' => const Color(0xff61448e),
    _ => const Color(0xff44586c),
  };
  Widget number(Visit v, int i) => Container(
    width: 32,
    height: 32,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: color(v),
      border: Border.all(color: Colors.white, width: 2),
      boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 3)],
    ),
    child: FittedBox(
      child: Text(
        '${i + 1}',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
  );
  @override
  Widget build(BuildContext context) {
    final trip = Journey(widget.visits);
    final stops = trip.stops;
    final points = trip.points;
    if (stops.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 36),
        child: Text(
          'No locations recorded for these visits.',
          textAlign: TextAlign.center,
        ),
      );
    }
    final km = (trip.meters / 1000).toStringAsFixed(2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(
            height: 300,
            child: FlutterMap(
              key: ValueKey(stops.map((v) => v.id).join(',')),
              options: MapOptions(
                initialCenter: points.first,
                initialZoom: 16,
                maxZoom: 19,
                backgroundColor: const Color(0xffdbe8df),
                initialCameraFit: points.toSet().length < 2
                    ? null
                    : CameraFit.coordinates(
                        coordinates: points,
                        padding: const EdgeInsets.all(40),
                        maxZoom: 17,
                      ),
                interactionOptions: const InteractionOptions(
                  flags:
                      InteractiveFlag.pinchZoom |
                      InteractiveFlag.doubleTapZoom |
                      InteractiveFlag.drag,
                ),
              ),
              children: [
                if (!offline)
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.huygenlabs.id8nxt',
                    maxNativeZoom: 19,
                    errorTileCallback: (_, _, _) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted && !offline) {
                          setState(() => offline = true);
                        }
                      });
                      WidgetsBinding.instance.ensureVisualUpdate();
                    },
                  ),
                if (stops.length > 1)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: points,
                        color: pine,
                        strokeWidth: 3.5,
                        borderColor: cream,
                        borderStrokeWidth: 2,
                      ),
                    ],
                  ),
                MarkerLayer(
                  markers: [
                    for (int i = 0; i < points.length; i++)
                      Marker(
                        point: points[i],
                        width: 48,
                        height: 48,
                        child: Semantics(
                          button: true,
                          label: 'Stop ${i + 1}, ${stops[i].shop}',
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => context.push('/visit/${stops[i].id}'),
                            child: Center(child: number(stops[i], i)),
                          ),
                        ),
                      ),
                  ],
                ),
                Align(
                  alignment: Alignment.bottomRight,
                  child: ColoredBox(
                    color: Colors.white,
                    child: offline
                        ? TextButton(
                            onPressed: () => setState(() => offline = false),
                            child: const Text(
                              'Route only · Reload tiles',
                              style: TextStyle(color: pine),
                            ),
                          )
                        : const Padding(
                            padding: EdgeInsets.all(3),
                            child: Text(
                              '© OpenStreetMap contributors',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 11,
                              ),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          '${stops.length} of ${widget.visits.length} visits mapped',
          style: labelStyle,
        ),
        if (stops.length > 1)
          Text('$km km straight-line distance between stops'),
        const SizedBox(height: 8),
        Text(
          [
            '${widget.visits.where((v) => v.outcome == "Order placed").length} orders',
            '${widget.visits.where((v) => v.outcome == "Follow up").length} follow-ups',
            '${widget.visits.where((v) => v.synced).length} synced',
          ].join('  ·  '),
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Divider(height: 26),
        for (int i = 0; i < stops.length; i++)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: number(stops[i], i),
            title: Text(stops[i].shop, style: labelStyle),
            subtitle: Text(
              '${DateFormat.jm().format(DateTime.fromMillisecondsSinceEpoch(stops[i].createdAt))} · ${stops[i].outcome}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/visit/${stops[i].id}'),
          ),
      ],
    );
  }
}
