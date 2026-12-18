import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/theme.dart';
import '../../models/visit.dart';
import '../../data/db/visit_db.dart';
import '../../services/visit_service.dart';
import '../visit_map.dart';

void toggleVisitPin(BuildContext context, VisitService service, Visit visit) {
  try {
    service.setPinned(visit.id, !visit.pinned);
  } catch (error, stack) {
    debugPrint('Pin update failed: $error\n$stack');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error is VisitWriteMismatch
              ? 'Pin wasn’t saved. Fully close Field Log and reopen it, then pin again.'
              : 'Could not save pin. Try again.',
        ),
      ),
    );
  }
}

class VisitDetail extends StatelessWidget {
  const VisitDetail(this.service, this.id, {super.key});
  final VisitService service;
  final String id;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: service,
    builder: (context, _) {
      final visit = service.store.find(id);
      final date = visit == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(visit.createdAt);
      final colors = Theme.of(context).colorScheme;
      return Scaffold(
        appBar: AppBar(
          title: const Text('Visit details'),
          actions: [
            if (visit != null)
              IconButton(
                tooltip: visit.pinned ? 'Unpin visit' : 'Pin visit',
                onPressed: () => toggleVisitPin(context, service, visit),
                icon: Icon(
                  visit.pinned ? Icons.push_pin : Icons.push_pin_outlined,
                ),
              ),
          ],
        ),
        body: SafeArea(
          child: visit == null
              ? const Center(child: Text('Visit unavailable'))
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 650),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(22, 12, 22, 30),
                      children: [
                        Text(
                          DateFormat.yMMMMEEEEd().add_jm().format(date!),
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                        const SizedBox(height: 8),
                        Text(visit.shop, style: titleStyle),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 16,
                          runSpacing: 6,
                          children: [
                            Text(
                              visit.outcome,
                              style: labelStyle.copyWith(color: colors.primary),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  visit.synced
                                      ? Icons.cloud_done_outlined
                                      : Icons.schedule,
                                  size: 18,
                                ),
                                const SizedBox(width: 5),
                                Text(visit.synced ? 'Synced' : 'Pending'),
                              ],
                            ),
                          ],
                        ),
                        const Divider(height: 36),
                        const Text('Note', style: labelStyle),
                        const SizedBox(height: 6),
                        SelectableText(
                          visit.note.isEmpty ? 'No note added' : visit.note,
                          style: const TextStyle(fontSize: 16, height: 1.4),
                        ),
                        if (visit.latitude != null &&
                            visit.longitude != null) ...[
                          const SizedBox(height: 24),
                          const Text('Shop location', style: labelStyle),
                          const SizedBox(height: 10),
                          VisitMap(visit.latitude!, visit.longitude!),
                        ],
                        if (visit.photo != null) ...[
                          const SizedBox(height: 24),
                          const Text('Shop photo', style: labelStyle),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: InteractiveViewer(
                              child: Image.file(
                                File('${service.directory}/${visit.photo}'),
                                semanticLabel: 'Shop photo',
                                errorBuilder: (_, _, _) =>
                                    const Text('Photo unavailable'),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
        ),
      );
    },
  );
}
