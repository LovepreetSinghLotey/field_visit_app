import "dart:io";
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/visit.dart';
import '../data/field_files.dart';
import '../data/db/visit_db.dart';

class OfflineException implements Exception {
  const OfflineException();
}

class VisitService extends ChangeNotifier {
  VisitService(
    this.store,
    this.upload, {
    this.directory,
    String profile = 'default',
  }) : files = directory == null ? null : FieldFiles(directory, profile) {
    final stamp = _readFile('sync')?['time'];
    if (stamp != null) lastSync = DateTime.fromMillisecondsSinceEpoch(stamp);
    final saved = _readFile('draft');
    if (saved != null && store.find(saved['id']) == null) draft = saved;
  }
  Map<String, dynamic>? _readFile(String name) {
    try {
      return files?.read(name);
    } on FormatException {
      debugPrint('Unreadable local $name file');
    } on FileSystemException {
      debugPrint('Could not open local $name file');
    }
    return null;
  }

  final FieldFiles? files;
  Map<String, dynamic>? draft;
  String? uploading;
  DateTime? lastSync;
  bool simulateFailure = false;
  int processed = 0, total = 0;
  final failures = <String, ({int attempts, String reason, DateTime retry})>{};
  void keepDraft(
    Map<String, dynamic> data,
    Uint8List? photo, {
    bool photoChanged = false,
  }) {
    if (photoChanged && photo != null) files?.bytes('draft.jpg', photo);
    files?.write('draft', data);
    draft = data;
    if (photoChanged && photo == null) files?.remove('draft.jpg');
    notifyListeners();
  }

  void discardDraft() {
    files?.remove('draft');
    draft = null;
    files?.remove('draft.jpg');
    notifyListeners();
  }

  void simulate(bool value) {
    simulateFailure = value;
    notifyListeners();
    if (!value) unawaited(sync());
  }

  final String? directory;
  final VisitStore store;
  final Future<void> Function(Visit) upload;
  bool syncing = false;
  bool paused = false;
  bool _again = false;
  bool _forceNext = false;
  List<Visit> today(DateTime day) => store.today(day);
  int get pending => store.pending().length;

  void save(
    String shop,
    String outcome,
    String note, {
    Uint8List? photo,
    double? latitude,
    double? longitude,
    String? draftId,
  }) {
    if (shop.trim().isEmpty || outcome.isEmpty) {
      throw ArgumentError('Missing shop or outcome');
    }
    final id = draftId ?? const Uuid().v4();
    final file = photo == null ? null : File("${directory!}/$id.jpg");
    try {
      file?.writeAsBytesSync(photo!, flush: true);
      store.put(
        Visit(
          id: id,
          photo: file == null ? null : "$id.jpg",
          latitude: latitude,
          longitude: longitude,
          shop: shop.trim(),
          outcome: outcome,
          note: note.trim(),
          createdAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );
    } catch (_) {
      if (file != null && file.existsSync()) file.deleteSync();
      rethrow;
    }
    if (draftId != null && draft?['id'] == draftId) {
      draft = null;
      try {
        discardDraft();
      } on FileSystemException {
        /* A committed ID suppresses recovery. */
      }
    }
    notifyListeners();
    unawaited(sync(force: false));
  }

  void setPinned(String id, bool pinned) {
    store.setPinned(id, pinned);
    notifyListeners();
  }

  void togglePause() {
    paused = !paused;
    notifyListeners();
    if (!paused) unawaited(sync());
  }

  Future<void> sync({bool force = true}) async {
    if (paused) {
      notifyListeners();
      return;
    }
    if (syncing) {
      _again = true;
      _forceNext = _forceNext || force;
      return;
    }
    syncing = true;
    try {
      do {
        _again = false;
        force = force || _forceNext;
        _forceNext = false;
        final now = DateTime.now();
        final queue = store
            .pending()
            .where(
              (v) => force || !(failures[v.id]?.retry.isAfter(now) ?? false),
            )
            .toList();
        force = false;
        if (queue.isEmpty) break;
        total = queue.length;
        processed = 0;
        for (final visit in queue) {
          if (paused) break;
          uploading = visit.id;
          notifyListeners();
          String? reason;
          try {
            if (simulateFailure) {
              await Future<void>.delayed(const Duration(milliseconds: 400));
              if (simulateFailure) throw const OfflineException();
            }
            await upload(visit).timeout(const Duration(seconds: 8));
            store.markSynced(visit.id);
            failures.remove(visit.id);
            lastSync = DateTime.now();
            try {
              files?.write('sync', {'time': lastSync!.millisecondsSinceEpoch});
            } on FileSystemException {
              /* The visit itself is already committed. */
            }
          } on OfflineException {
            reason = simulateFailure
                ? 'Simulated outage'
                : 'No network connection';
          } on TimeoutException {
            reason = 'Request timed out';
          } catch (_) {
            reason = 'Could not confirm sync';
          }
          if (reason != null) {
            final attempts = (failures[visit.id]?.attempts ?? 0) + 1;
            final seconds = (15 << (attempts - 1).clamp(0, 5)).clamp(15, 300);
            failures[visit.id] = (
              attempts: attempts,
              reason: reason,
              retry: DateTime.now().add(Duration(seconds: seconds)),
            );
          }
          processed++;
          uploading = null;
          notifyListeners();
        }
      } while (_again && !paused);
    } finally {
      syncing = false;
      uploading = null;
      notifyListeners();
    }
  }
}
