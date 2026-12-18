import "../services/accounts.dart";

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:path_provider/path_provider.dart';

import '../data/db/visit_db.dart';
import '../models/visit.dart';
import '../services/visit_service.dart';

final getIt = GetIt.instance;
Future<void> configureDependencies() async {
  final dir = await getApplicationDocumentsDirectory();
  final stores = <String, VisitService>{};
  final accounts = Accounts(
    (id) => stores.putIfAbsent(
      id,
      () => VisitService(
        VisitDb(dir.path, name: id),
        LocalEndpoint().send,
        directory: dir.path,
        profile: id,
      ),
    ),
  );
  await accounts.load();
  getIt.registerSingleton(accounts);
}

class LocalEndpoint {
  final Map<String, Visit> received = {};
  Future<void> send(Visit visit) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if ((await Connectivity().checkConnectivity()).contains(
      ConnectivityResult.none,
    )) {
      throw const OfflineException();
    }
    received[visit.id] = visit;
  }
}
