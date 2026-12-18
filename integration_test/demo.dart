import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:integration_test/integration_test.dart';
import 'package:id8nxt/data/db/visit_db.dart';
import 'package:id8nxt/main.dart';
import 'package:id8nxt/models/visit.dart';
import 'package:id8nxt/services/accounts.dart';
import 'package:id8nxt/services/visit_service.dart';

class SampleLocation extends GeolocatorPlatform {
  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.whileInUse;
  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async => Position(
    latitude: 37.779,
    longitude: -122.423,
    timestamp: DateTime.now(),
    accuracy: 3,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  testWidgets('Field Log guided demo', (tester) async {
    GeolocatorPlatform.instance = SampleLocation();
    FlutterSecureStorage.setMockInitialValues({});
    final dir = Directory.systemTemp.createTempSync('field-demo');
    VisitDb open() => VisitDb(dir.path, name: 'field-demo');
    var db = open();
    final now = DateTime.now();
    final locations = [
      ('Cedar Books', 37.772, -122.431, 'Order placed'),
      ('Union Grocer', 37.775, -122.429, 'No order'),
      ('Elm Florist', 37.776, -122.425, 'Follow up'),
      ('Park Bakery', 37.779, -122.423, 'Follow up'),
    ];
    for (int i = 0; i < locations.length; i++) {
      final v = locations[i];
      db.put(
        Visit(
          id: 'sample-$i',
          shop: v.$1,
          latitude: v.$2,
          longitude: v.$3,
          outcome: v.$4,
          note: [
            'Deliver on Monday.',
            'Restocked yesterday.',
            'Call the owner on Friday.',
            'Bring the smaller display stand.',
          ][i],
          createdAt: now
              .subtract(Duration(minutes: i == 3 ? 1440 : 120 - i * 42))
              .millisecondsSinceEpoch,
          synced: true,
        ),
      );
    }
    Future<void> wait(int ms) async {
      await Future<void>.delayed(Duration(milliseconds: ms));
      await tester.pump();
    }

    Future<void> start() async {
      final service = VisitService(
        db,
        (_) async => Future<void>.delayed(const Duration(seconds: 2)),
        directory: dir.path,
      );
      service.simulate(true);
      final accounts = Accounts((_) => service);
      await accounts.load();
      if (accounts.isNew) {
        await accounts.authenticate(
          'agent@example.org',
          '451276',
          displayName: 'Rina',
        );
      }
      await tester.pumpWidget(FieldLog(accounts));
      await wait(1200);
    }

    Future<void> tap(Finder f, int ms) async {
      await tester.tap(f.first);
      await wait(ms);
    }

    await start();
    debugPrint('START_FIELD_DEMO');
    await wait(4300);
    await tap(find.text('Log visit'), 2500);
    await tap(find.text('Park Bakery'), 3400);
    await tap(find.text('Order placed'), 2000);
    await tester.enterText(
      find.byType(TextFormField).last,
      'Display installed. Order confirmed.',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await wait(2400);
    await tester.pageBack();
    await wait(2600);
    await tester.pumpWidget(const ColoredBox(color: Color(0xff005347)));
    db.db.close();
    db = open();
    await start();
    await tap(find.text('Resume draft'), 3200);
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -360),
    );
    await wait(2600);
    await tap(find.text('Save visit'), 3500);
    await tap(find.byTooltip('Sync center'), 3500);
    await tap(find.text('Simulate outage'), 5200);
    await tester.pageBack();
    await wait(2200);
    await tap(find.text('Journey'), 3600);
    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -300),
    );
    await wait(4000);
    await tap(find.text('4').hitTestable(), 4600);
    expect(find.text('Visit details'), findsOneWidget);
    await tester.pageBack();
    await wait(1800);
    await tester.dragFrom(const Offset(24, 620), const Offset(0, -340));
    await wait(4000);
    debugPrint('END_FIELD_DEMO');
    await wait(1500);
    await tester.pumpWidget(const SizedBox());
    db.db.close();
    dir.deleteSync(recursive: true);
  }, timeout: const Timeout(Duration(minutes: 3)));
}
