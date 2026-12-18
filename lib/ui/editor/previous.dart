import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../services/history.dart';
import '../../core/theme/theme.dart';

class Previous extends StatelessWidget {
  const Previous(
    this.history,
    this.query,
    this.point,
    this.select, {
    super.key,
  });
  final ShopHistory history;
  final String query;
  final LatLng? point;
  final ValueChanged<String> select;
  @override
  Widget build(BuildContext context) {
    final exact = history.shops[shopKey(query)];
    final matches = history.matches(query, point);
    if (matches.isEmpty) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 8),
      decoration: BoxDecoration(
        color: colors.secondaryContainer.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              exact != null
                  ? 'Last visit · ${DateFormat.yMMMd().format(DateTime.fromMillisecondsSinceEpoch(exact.first.createdAt))}'
                  : query.trim().isEmpty
                  ? 'Visited within 500 m'
                  : 'Previous shops',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: colors.primary,
              ),
            ),
            if (exact == null)
              for (final v in matches)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(v.shop, style: labelStyle),
                  subtitle: Text(v.outcome),
                  trailing: const Icon(Icons.north_west, size: 18),
                  onTap: () => select(v.shop),
                )
            else ...[
              const SizedBox(height: 6),
              Text(exact.first.outcome, style: labelStyle),
              if (exact.first.note.isNotEmpty)
                Text(
                  exact.first.note,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              TextButton.icon(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  showDragHandle: true,
                  useSafeArea: true,
                  builder: (sheet) => ListView(
                    shrinkWrap: true,
                    children: [
                      for (final v in exact)
                        ListTile(
                          title: Text(v.outcome),
                          subtitle: Text(
                            [
                              DateFormat.yMMMd().add_jm().format(
                                DateTime.fromMillisecondsSinceEpoch(
                                  v.createdAt,
                                ),
                              ),
                              if (v.note.isNotEmpty) v.note,
                            ].join('\n'),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            Navigator.pop(sheet);
                            context.push('/visit/${v.id}');
                          },
                        ),
                    ],
                  ),
                ),
                icon: const Icon(Icons.history),
                label: Text('Visit history (${exact.length})'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
