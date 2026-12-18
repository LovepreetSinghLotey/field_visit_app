import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class VisitMap extends StatefulWidget {
  const VisitMap(this.latitude, this.longitude, {this.onPick, super.key});
  final double latitude, longitude;
  final ValueChanged<LatLng>? onPick;
  @override
  State<VisitMap> createState() => _VisitMapState();
}

class _VisitMapState extends State<VisitMap> {
  bool failed = false;
  @override
  Widget build(BuildContext context) {
    final point = LatLng(widget.latitude, widget.longitude);
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 170,
            width: double.infinity,
            child: failed
                ? ColoredBox(
                    color: colors.surfaceContainerHigh,
                    child: Center(
                      child: TextButton.icon(
                        onPressed: () => setState(() => failed = false),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Map unavailable · Retry'),
                      ),
                    ),
                  )
                : FlutterMap(
                    options: MapOptions(
                      initialCenter: point,
                      initialZoom: 16,
                      maxZoom: 19,
                      interactionOptions: const InteractionOptions(
                        flags:
                            InteractiveFlag.pinchZoom |
                            InteractiveFlag.doubleTapZoom,
                      ),
                      onTap: widget.onPick == null
                          ? null
                          : (_, location) => widget.onPick!(location),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.huygenlabs.id8nxt',
                        maxNativeZoom: 19,
                        errorTileCallback: (_, _, _) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted && !failed) {
                              setState(() => failed = true);
                            }
                          });
                          WidgetsBinding.instance.ensureVisualUpdate();
                        },
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: point,
                            width: 44,
                            height: 44,
                            alignment: Alignment.topCenter,
                            child: const Icon(
                              Icons.location_pin,
                              color: Color(0xffac3514),
                              size: 44,
                              shadows: [
                                Shadow(color: Colors.white, blurRadius: 5),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Align(
                        alignment: Alignment.bottomRight,
                        child: ColoredBox(
                          color: Colors.white,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 2,
                            ),
                            child: Text(
                              '© OpenStreetMap contributors',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 6),
        SelectableText(
          '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}',
          style: TextStyle(color: colors.onSurfaceVariant),
        ),
        if (widget.onPick != null && !failed)
          const Text('Tap the map to adjust the shop location.'),
      ],
    );
  }
}
