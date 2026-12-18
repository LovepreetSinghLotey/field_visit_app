import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:id8nxt/models/visit.dart';
import 'package:id8nxt/services/history.dart';
import 'package:id8nxt/services/visit_service.dart';

import 'visits_test.dart' show MemoryStore;

void main() {
  const first = Visit(
    id: 'a',
    shop: 'Hill Road',
    note: 'Bring samples',
    outcome: 'Follow up',
    createdAt: 1,
    latitude: 0,
    longitude: 0,
  );
  final last = first.copyWith(
    id: 'b',
    shop: ' HILL  road ',
    createdAt: 2,
    pinned: true,
    longitude: 0.001,
  );
  test('nearby matches deduplicate and prefer the latest visit', () {
    final history = ShopHistory([first, last]);
    expect(history.matches('hill', null), [last]);
    expect(history.matches('', const LatLng(0, 0)), [last]);
    expect(history.matches('', const LatLng(0, 2)), isEmpty);
    expect(history.shops['hill road'], [last, first]);
  });
  test('journey ignores pin order and unmapped entries', () {
    final trip = Journey([
      last,
      first.copyWith(id: 'c', latitude: null),
      first,
    ]);
    expect(trip.stops, [first, last]);
    expect(trip.meters, closeTo(111, 1));
  });
  test('draft survives a fresh service, is private and is cleared on save', () {
    final dir = Directory.systemTemp.createTempSync();
    addTearDown(() => dir.deleteSync(recursive: true));
    final store = MemoryStore();
    VisitService load(String profile) =>
        VisitService(store, (_) async {}, directory: dir.path, profile: profile)
          ..togglePause();
    load('alice').keepDraft(
      {'id': 'draft1', 'shop': 'Hill Road', 'photo': true},
      Uint8List.fromList([2, 4]),
      photoChanged: true,
    );
    expect(load('bob').draft, isNull);
    final restored = load('alice');
    expect(restored.draft?['shop'], 'Hill Road');
    expect(restored.files!.file('draft.jpg').readAsBytesSync(), [2, 4]);
    restored.save('Hill Road', 'Follow up', '', draftId: 'draft1');
    expect(load('alice').draft, isNull);
    expect(restored.files!.file('draft.jpg').existsSync(), isFalse);
  });
  test('automatic attempts back off and manual retry bypasses delay', () async {
    final store = MemoryStore()..put(first);
    var calls = 0;
    final service = VisitService(store, (_) async {
      if (++calls < 3) throw const OfflineException();
    });
    await service.sync();
    expect(service.failures['a']!.reason, 'No network connection');
    await service.sync(force: false);
    expect(calls, 1);
    await service.sync();
    expect(
      service.failures['a']!.retry.difference(DateTime.now()).inSeconds,
      greaterThanOrEqualTo(28),
    );
    await service.sync();
    expect(service.lastSync, isNotNull);
    expect(service.failures, isEmpty);
    expect(service.pending, 0);
  });

  test('last sync is local to its profile and survives restart', () async {
    final dir = Directory.systemTemp.createTempSync();
    addTearDown(() => dir.deleteSync(recursive: true));
    final store = MemoryStore()..put(first);
    VisitService load(String name) =>
        VisitService(store, (_) async {}, directory: dir.path, profile: name);
    final service = load('one');
    await service.sync();
    expect(
      load('one').lastSync?.millisecondsSinceEpoch,
      service.lastSync!.millisecondsSinceEpoch,
    );
    expect(load('two').lastSync, isNull);
  });
  test('a leftover draft cannot duplicate an already committed visit', () {
    final dir = Directory.systemTemp.createTempSync();
    addTearDown(() => dir.deleteSync(recursive: true));
    final store = MemoryStore();
    VisitService load() =>
        VisitService(store, (_) async {}, directory: dir.path);
    load().keepDraft({'id': first.id, 'shop': first.shop}, null);
    store.put(first);
    expect(load().draft, isNull);
    expect(store.rows.length, 1);
  });
}
