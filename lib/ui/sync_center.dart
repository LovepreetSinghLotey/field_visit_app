import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../services/visit_service.dart';
import '../core/theme/theme.dart';

class SyncCenter extends StatelessWidget {
  const SyncCenter(this.service, {super.key});
  final VisitService service;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Sync center')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListenableBuilder(
            listenable: service,
            builder: (context, _) {
              final queue = service.store.pending();
              final busy = service.syncing;
              final last = service.lastSync;
              return ListView(
                padding: const EdgeInsets.all(22),
                children: [
                  Text(
                    '${service.store.search('').length} saved locally',
                    style: titleStyle,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    last == null
                        ? 'No successful sync yet'
                        : 'Last synced ${DateFormat.MMMd().add_jm().format(last)}',
                  ),
                  const SizedBox(height: 22),
                  Text(
                    busy
                        ? 'Processing ${service.processed} of ${service.total}'
                        : queue.isEmpty
                        ? 'All visits synced'
                        : '${queue.length} waiting to sync',
                    style: labelStyle,
                  ),
                  const SizedBox(height: 10),
                  TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 240),
                    tween: Tween(
                      end: busy && service.total > 0
                          ? service.processed / service.total
                          : queue.isEmpty
                          ? 1.0
                          : 0.0,
                    ),
                    builder: (_, v, _) => LinearProgressIndicator(
                      value: v,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (service.paused)
                    FilledButton(
                      onPressed: service.togglePause,
                      child: const Text('Resume sync'),
                    )
                  else if (queue.isNotEmpty)
                    FilledButton(
                      onPressed: busy ? null : () => service.sync(),
                      child: Text(busy ? 'Syncing…' : 'Retry now'),
                    ),
                  const SizedBox(height: 12),
                  if (!service.paused)
                    TextButton.icon(
                      onPressed: service.togglePause,
                      icon: const Icon(Icons.pause),
                      label: const Text("Pause sync"),
                    ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Simulate outage', style: labelStyle),
                    subtitle: const Text(
                      'Demo only. Turn off to retry immediately.',
                    ),
                    value: service.simulateFailure,
                    onChanged: service.simulate,
                  ),
                  const Text(
                    'Sync uses a local demo endpoint. Visits and photos stay on this phone.',
                  ),
                  const Divider(height: 34),
                  for (final v in queue)
                    Builder(
                      builder: (_) {
                        final failure = service.failures[v.id];
                        final active = service.uploading == v.id;
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(active ? Icons.sync : Icons.schedule),
                          title: Text(v.shop),
                          subtitle: Text(
                            active
                                ? 'Sending…'
                                : service.paused
                                ? 'Paused'
                                : failure == null
                                ? 'Waiting'
                                : '${failure.reason} · Attempt ${failure.attempts}\nRetry after ${DateFormat.jms().format(failure.retry)}',
                          ),
                          trailing: v.photo == null
                              ? null
                              : const Icon(Icons.photo_camera_outlined),
                        );
                      },
                    ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}
