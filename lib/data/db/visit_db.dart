import 'package:isar_plus/isar_plus.dart';

import '../../models/visit.dart';

class VisitWriteMismatch implements Exception {
  const VisitWriteMismatch();
}

abstract interface class VisitStore {
  List<Visit> today(DateTime day);
  List<Visit> pending();
  List<Visit> search(String query);
  void put(Visit visit);
  Visit? find(String id);
  void setPinned(String id, bool pinned);
  void markSynced(String id);
}

class VisitDb implements VisitStore {
  VisitDb(String directory, {String name = Isar.defaultName})
    : db = Isar.open(
        schemas: [VisitSchema],
        name: name,
        directory: directory,
        inspector: false,
      );
  final Isar db;
  @override
  List<Visit> search(String query) => db.visits
      .where()
      .shopContains(query, caseSensitive: false)
      .or()
      .noteContains(query, caseSensitive: false)
      .or()
      .outcomeContains(query, caseSensitive: false)
      .sortByPinnedDesc()
      .thenByCreatedAtDesc()
      .findAll();
  @override
  List<Visit> today(DateTime day) {
    final start = DateTime(day.year, day.month, day.day);
    final end = DateTime(day.year, day.month, day.day + 1);
    return db.visits
        .where()
        .createdAtBetween(
          start.millisecondsSinceEpoch,
          end.millisecondsSinceEpoch - 1,
        )
        .sortByPinnedDesc()
        .thenByCreatedAtDesc()
        .findAll();
  }

  @override
  List<Visit> pending() => db.visits.where().syncedEqualTo(false).findAll();
  @override
  void put(Visit visit) => db.write((txn) => txn.visits.put(visit));

  @override
  Visit? find(String id) => db.visits.get(id);

  // Read inside the transaction so an upload cannot overwrite a newer pin.
  void _change(String id, Visit Function(Visit) change) {
    db.write((txn) {
      final current = txn.visits.get(id);
      if (current == null) throw StateError('Visit no longer exists');
      final updated = change(current);
      txn.visits.put(updated);
      final saved = txn.visits.get(id);
      if (saved?.pinned != updated.pinned || saved?.synced != updated.synced) {
        throw const VisitWriteMismatch();
      }
    });
  }

  @override
  void setPinned(String id, bool pinned) =>
      _change(id, (v) => v.copyWith(pinned: pinned));
  @override
  void markSynced(String id) => _change(id, (v) => v.copyWith(synced: true));
}
