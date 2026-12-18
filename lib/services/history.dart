import 'package:latlong2/latlong.dart';

import '../models/visit.dart';

String shopKey(String name) =>
    name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
LatLng? pointOf(Visit v) => v.latitude == null || v.longitude == null
    ? null
    : LatLng(v.latitude!, v.longitude!);
const distance = Distance(roundResult: false);

class ShopHistory {
  ShopHistory(List<Visit> visits) {
    for (final v in visits) {
      (shops[shopKey(v.shop)] ??= []).add(v);
    }
    for (final history in shops.values) {
      history.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
  }
  final shops = <String, List<Visit>>{};
  List<Visit> matches(String query, LatLng? point) {
    final key = shopKey(query);
    if (key.isEmpty && point == null) return [];
    final result = <Visit>[];
    final meters = <String, double>{};
    for (final items in shops.values) {
      final latest = items.first;
      if (key.isNotEmpty) {
        if (shopKey(latest.shop).contains(key)) result.add(latest);
      } else {
        final known = items.map(pointOf).nonNulls.firstOrNull;
        if (known == null) continue;
        final d = distance(point!, known);
        if (d <= 500) {
          meters[latest.id] = d;
          result.add(latest);
        }
      }
    }
    result.sort(
      (a, b) => key.isEmpty
          ? meters[a.id]!.compareTo(meters[b.id]!)
          : b.createdAt.compareTo(a.createdAt),
    );
    return result.take(3).toList();
  }
}

class Journey {
  Journey(Iterable<Visit> visits)
    : stops = visits.where((v) => pointOf(v) != null).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  final List<Visit> stops;
  List<LatLng> get points => stops.map((v) => pointOf(v)!).toList();
  double get meters {
    final p = points;
    double total = 0;
    for (int i = 1; i < p.length; i++) {
      total += distance(p[i - 1], p[i]);
    }
    return total;
  }
}
