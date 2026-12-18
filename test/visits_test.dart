import 'dart:io';
import 'dart:typed_data';

import "package:flutter_secure_storage/flutter_secure_storage.dart";
import "package:id8nxt/services/accounts.dart";

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:id8nxt/main.dart';
import 'package:id8nxt/data/db/visit_db.dart';
import 'package:id8nxt/models/visit.dart';
import 'package:id8nxt/services/visit_service.dart';

class MemoryStore implements VisitStore {
  @override
  Visit? find(String id) => rows[id];
  @override
  List<Visit> search(String query) =>
      rows.values.where((v) => v.shop.contains(query)).toList();
  @override
  void setPinned(String id, bool pinned) =>
      rows[id] = rows[id]!.copyWith(pinned: pinned);
  @override
  void markSynced(String id) => rows[id] = rows[id]!.copyWith(synced: true);
  final rows = <String, Visit>{};
  @override
  List<Visit> pending() => rows.values.where((v) => !v.synced).toList();
  @override
  void put(Visit visit) => rows[visit.id] = visit;
  @override
  List<Visit> today(DateTime day) => rows.values.toList()
    ..sort(
      (a, b) => a.pinned == b.pinned
          ? b.createdAt.compareTo(a.createdAt)
          : a.pinned
          ? -1
          : 1,
    );
}

void main() {
  late MemoryStore store;
  setUp(() => store = MemoryStore());
  test(
    'failed upload survives service restart and retries once with original ID',
    () async {
      final offline = VisitService(
        store,
        (_) async => throw Exception('offline'),
      );
      offline.save(' Market ', 'No order', ' later ');
      final original = store.pending().single;
      expect(original.shop, 'Market');
      expect(original.note, 'later');
      await Future<void>.delayed(Duration.zero);
      expect(store.pending(), [original]);
      final ids = <String>[];
      final online = VisitService(store, (v) async => ids.add(v.id));
      await online.sync();
      await online.sync();
      expect(ids, [original.id]);
      expect(store.rows.values.single.synced, isTrue);
    },
  );
  test(
    'a save during an upload is queued without concurrent requests',
    () async {
      final gate = Completer<void>();
      final shops = <String>[];
      final service = VisitService(store, (v) async {
        shops.add(v.shop);
        await gate.future;
      });
      service.save('A', 'Follow up', '');
      service.save('B', 'No order', '');
      expect(shops, ['A']);
      expect(service.pending, 2);
      gate.complete();
      await Future<void>.delayed(Duration.zero);
      expect(shops, ['A', 'B']);
      expect(service.pending, 0);
    },
  );
  test('one failed visit does not block the rest', () async {
    final service = VisitService(store, (v) async {
      if (v.shop == 'A') throw Exception();
    });
    service.togglePause();
    service.save('A', 'Follow up', '');
    service.save('B', 'No order', '');
    service.togglePause();
    await Future<void>.delayed(Duration.zero);
    expect(store.pending().single.shop, 'A');
  });
  testWidgets('validate, save offline and resume sync', (tester) async {
    final service = VisitService(store, (_) async {})..togglePause();
    FlutterSecureStorage.setMockInitialValues({});
    final accounts = Accounts((_) => service);
    await accounts.authenticate(
      "agent@example.com",
      "234567",
      displayName: "Agent",
    );
    await tester.pumpWidget(FieldLog(accounts));
    await tester.tap(find.text('Log visit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '   ');
    await tester.tap(find.text('Save visit'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a shop name'), findsOneWidget);
    expect(find.text('Choose an outcome'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Corner Mart');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Order placed').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, 'Return Friday');
    await tester.tap(find.text('Save visit'));
    await tester.pumpAndSettle();
    for (final text in [
      'Corner Mart',
      'Order placed',
      'Return Friday',
      'Pending',
    ]) {
      expect(find.text(text), findsOneWidget);
    }
    await tester.tap(find.text('Resume'));
    await tester.pumpAndSettle();
    expect(find.text('Synced'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
  test('profile isolation, wrong PIN and appearance survive restart', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final profiles = <String, VisitService>{};
    VisitService open(String id) => profiles.putIfAbsent(
      id,
      () => VisitService(MemoryStore(), (_) async {})..togglePause(),
    );
    final first = Accounts(open);
    expect(
      await first.authenticate(
        'alex@example.org',
        '654321',
        displayName: 'Alex',
      ),
      isNull,
    );
    first.visits!.save('One', 'Follow up', '');
    await first.appearance(ThemeMode.dark);
    await first.signOut();
    final next = Accounts(open);
    await next.load();
    expect(next.active, isNull);
    expect(next.mode, ThemeMode.dark);
    expect(await next.authenticate('alex@example.org', '123456'), isNotNull);
    expect(next.visits, isNull);
    expect(
      await next.authenticate('b@example.org', '654321', displayName: 'Sam'),
      isNull,
    );
    expect(next.visits!.pending, 0);
    await next.signOut();
    expect(await next.authenticate('Alex@example.org', '654321'), isNull);
    expect(next.visits!.pending, 1);
  });
  testWidgets('create profile, search visits, switch theme and sign out', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    final service = VisitService(store, (_) async {})..togglePause();
    service.save('Oak Market', 'Order placed', '');
    service.save('City Bakery', 'No order', '');
    final accounts = Accounts((_) => service);
    await tester.pumpWidget(FieldLog(accounts));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Alex');
    await tester.enterText(fields.at(1), 'alex@example.org');
    await tester.enterText(fields.at(2), '123456');
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Search visits'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Oak');
    await tester.pumpAndSettle();
    expect(find.text('Oak Market'), findsOneWidget);
    expect(find.text('City Bakery'), findsNothing);
    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(accounts.mode, ThemeMode.dark);
    await tester.ensureVisible(find.text('Sign out'));
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(accounts.active, isNull);
    await tester.pumpWidget(const SizedBox());
  });

  test('photo bytes and coordinates stay with the offline visit', () {
    final dir = Directory.systemTemp.createTempSync();
    addTearDown(() => dir.deleteSync(recursive: true));
    final service = VisitService(store, (_) async {}, directory: dir.path)
      ..togglePause();
    final bytes = Uint8List.fromList([1, 2, 3]);
    service.save(
      'Shop',
      'Order placed',
      '',
      photo: bytes,
      latitude: 0,
      longitude: -35.75,
    );
    final visit = store.pending().single;
    expect(File('${dir.path}/${visit.photo}').readAsBytesSync(), bytes);
    expect(visit.latitude, 0);
    expect(visit.longitude, -35.75);
  });

  testWidgets('pins reorder cards and toolbar stays visible while scrolling', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    final service = VisitService(store, (_) async {})..togglePause();
    for (var i = 0; i < 12; i++) {
      store.put(
        Visit(
          id: '$i',
          shop: 'Shop $i',
          outcome: 'Follow up',
          note: '',
          createdAt: 1000 - i,
        ),
      );
    }
    final accounts = Accounts((_) => service);
    await accounts.authenticate(
      'alex@example.org',
      '654321',
      displayName: 'Alex',
    );
    await tester.pumpWidget(FieldLog(accounts));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -210));
    await tester.pumpAndSettle();
    final pin = find.byTooltip('Pin visit').at(1);
    await tester.ensureVisible(pin);
    await tester.tap(pin);
    await tester.pumpAndSettle();
    expect(store.today(DateTime.now()).first.id, '1');
    await tester.ensureVisible(find.byTooltip('Unpin visit'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Unpin visit'));
    await tester.pumpAndSettle();
    expect(store.today(DateTime.now()).first.id, '0');
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Profile').hitTestable(), findsOneWidget);
    expect(tester.getSize(find.byType(AppBar)).height, 68);
    await tester.pumpWidget(const SizedBox());
  });

  test('restore the last signed-in profile until explicit sign-out', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final services = <String, VisitService>{};
    VisitService open(String id) => services.putIfAbsent(
      id,
      () => VisitService(MemoryStore(), (_) async {}),
    );
    final accounts = Accounts(open);
    await accounts.authenticate('a@example.org', '654321', displayName: 'Alex');
    final restored = Accounts(open);
    await restored.load();
    expect(restored.active, 'a@example.org');
    expect(restored.visits, same(accounts.visits));
    await restored.signOut();
    await restored.authenticate('b@example.org', '123456', displayName: 'Sam');
    await restored.signOut();
    await restored.authenticate('B@example.org', '123456');
    await restored.appearance(ThemeMode.dark);
    final reopened = Accounts(open);
    await reopened.load();
    expect(reopened.name, 'Sam');
    expect(reopened.visits, same(restored.visits));
    expect(reopened.visits, isNot(same(accounts.visits)));
    await reopened.signOut();
    final signedOut = Accounts(open);
    await signedOut.load();
    expect(signedOut.active, isNull);
    expect(signedOut.visits, isNull);
  });

  testWidgets('details show full note and pin survives an upload', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    final gate = Completer<void>();
    final service = VisitService(store, (_) => gate.future);
    final accounts = Accounts((_) => service);
    await accounts.authenticate(
      'agent@example.org',
      '654321',
      displayName: 'Morgan',
    );
    const note =
        'Long first line of visit notes.\nReturn with the revised order next Friday.';
    service.save('Station Books', 'Follow up', note);
    await tester.pumpWidget(FieldLog(accounts));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Station Books'));
    await tester.pumpAndSettle();
    expect(find.text('Visit details'), findsOneWidget);
    expect(find.text(note), findsOneWidget);
    await tester.tap(find.byTooltip('Pin visit'));
    await tester.pumpAndSettle();
    gate.complete();
    await tester.pumpAndSettle();
    expect(store.rows.values.single.synced, isTrue);
    expect(store.rows.values.single.pinned, isTrue);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byTooltip('Unpin visit'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
