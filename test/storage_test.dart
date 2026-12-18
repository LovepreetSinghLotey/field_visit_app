import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:id8nxt/data/db/visit_db.dart';
import 'package:id8nxt/models/visit.dart';
import 'package:isar_plus/isar_plus.dart';

void main() {
  final core = Platform.environment['ISAR_CORE'];
  test('pending rows survive reopening and respect local midnight', () async {
    await Isar.initialize(core!);
    final dir = Directory.systemTemp.createTempSync();
    var store = VisitDb(dir.path);
    addTearDown(() {
      store.db.close();
      dir.deleteSync(recursive: true);
    });
    final day = DateTime(2026, 12, 18);
    final visit = Visit(
      id: 'today',
      shop: 'Bakery',
      note: 'Fresh bread',
      latitude: 12.123,
      longitude: 74.456,
      photo: 'shop.jpg',
      outcome: 'No order',
      createdAt: day.millisecondsSinceEpoch,
    );
    store.put(visit);
    store.put(visit.copyWith(id: 'yesterday', createdAt: visit.createdAt - 1));
    store.setPinned('yesterday', true);
    store.db.close();
    store = VisitDb(dir.path);
    expect(store.today(day), [visit]);
    expect(store.search('BREAD').first.id, 'yesterday');
    store.markSynced('yesterday');
    expect(store.search('BREAD').first.pinned, isTrue);
    store.setPinned('yesterday', false);
    expect(store.search('BREAD').first.id, 'today');
    expect(store.search('BREAD').last.synced, isTrue);
    expect(store.search('BREAD'), hasLength(2));
    expect(store.search('BAKE'), hasLength(2));
    expect(store.search('order'), hasLength(2));
    final other = VisitDb(dir.path, name: 'other');
    expect(other.search(''), isEmpty);
    final plain = visit.copyWith(
      id: "92b3f959-1217-4e2c-a7eb-a47a200a97c2",
      photo: null,
      latitude: null,
      longitude: null,
    );
    other.put(plain);
    other.setPinned(plain.id, true);
    other.markSynced(plain.id);
    expect(other.today(day).single, plain.copyWith(pinned: true, synced: true));
    other.db.close();
    expect(store.pending().single.id, 'today');
    store.put(visit.copyWith(synced: true));
    expect(store.pending(), isEmpty);
    expect(store.today(day).single.synced, isTrue);
  }, skip: core == null ? 'Set ISAR_CORE to the native Isar library' : false);
}
