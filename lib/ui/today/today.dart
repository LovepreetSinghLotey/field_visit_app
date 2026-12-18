import 'journey.dart';
import '../detail/detail.dart';

import 'package:flutter/services.dart';

import '../../models/visit.dart';
import '../../core/theme/theme.dart';
import '../../services/accounts.dart';
import '../account/account.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../services/visit_service.dart';

class Today extends StatefulWidget {
  const Today(this.service, this.accounts, {super.key});
  final VisitService service;
  final Accounts accounts;
  @override
  State<Today> createState() => _TodayState();
}

class _TodayState extends State<Today> {
  late final Timer timer;
  late final AppLifecycleListener lifecycle;
  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(onResume: widget.service.sync);
    timer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => widget.service.sync(force: false),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.service.sync();
    });
  }

  @override
  void dispose() {
    timer.cancel();
    lifecycle.dispose();
    super.dispose();
  }

  DateTime? selected;
  bool searching = false, mapped = false;
  String query = '';
  Future<void> pick() async {
    final now = DateTime.now();
    final result = await showDatePicker(
      context: context,
      initialDate: selected ?? now,
      firstDate: DateTime(2000),
      lastDate: now,
    );
    if (mounted && result != null) setState(() => selected = result);
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service;
    final streetHeight = MediaQuery.sizeOf(context).width.clamp(0, 480) * .32;
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: service,
          builder: (context, _) {
            if (widget.accounts.active == null) return const SizedBox();
            final now = DateTime.now();
            final allDates = searching && selected == null;
            final day = selected ?? now;
            final visits = allDates
                ? service.store.search(query)
                : service
                      .today(day)
                      .where(
                        (v) => [v.shop, v.outcome, v.note].any(
                          (s) => s.toLowerCase().contains(query.toLowerCase()),
                        ),
                      )
                      .toList();
            final pending = service.pending;
            return Column(
              children: [
                Expanded(
                  child: CustomScrollView(
                    slivers: [
                      SliverAppBar(
                        pinned: true,
                        backgroundColor: pine,
                        surfaceTintColor: Colors.transparent,
                        systemOverlayStyle: SystemUiOverlayStyle.light,
                        toolbarHeight: 68,
                        expandedHeight: 68 + streetHeight,
                        title: const BrandTitle(),
                        actions: [
                          Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: IconButton(
                              tooltip: 'Profile',
                              onPressed: () => context.push('/profile'),
                              icon: CircleAvatar(
                                backgroundColor: lime,
                                foregroundColor: pine,
                                child: Text(
                                  widget.accounts.name.characters.first
                                      .toUpperCase(),
                                  style: labelStyle,
                                ),
                              ),
                            ),
                          ),
                        ],
                        flexibleSpace: Padding(
                          padding: EdgeInsets.only(
                            top: MediaQuery.paddingOf(context).top + 68,
                          ),
                          child: ClipRect(
                            child: OverflowBox(
                              alignment: Alignment.bottomCenter,
                              minHeight: streetHeight,
                              maxHeight: streetHeight,
                              child: Image.asset(
                                'assets/brand/street.png',
                                fit: BoxFit.cover,
                                alignment: Alignment.bottomCenter,
                                excludeFromSemantics: true,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: PageWidth(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      allDates
                                          ? 'All visits'
                                          : DateUtils.isSameDay(day, now)
                                          ? 'Today'
                                          : DateFormat.MMMd().format(day),
                                      style: titleStyle,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Filter by date',
                                    onPressed: pick,
                                    icon: const Icon(
                                      Icons.calendar_month_outlined,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: searching
                                        ? 'Close search'
                                        : 'Search visits',
                                    onPressed: () => setState(() {
                                      searching = !searching;
                                      mapped = false;
                                      query = '';
                                    }),
                                    icon: Icon(
                                      searching
                                          ? Icons.close
                                          : Icons.search_rounded,
                                    ),
                                  ),
                                ],
                              ),
                              if (searching)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  child: TextField(
                                    autofocus: true,
                                    decoration: const InputDecoration(
                                      hintText: 'Shop, outcome or note',
                                      prefixIcon: Icon(Icons.search),
                                    ),
                                    onChanged: (value) =>
                                        setState(() => query = value.trim()),
                                  ),
                                ),
                              if (selected != null)
                                InputChip(
                                  label: Text(DateFormat.yMMMd().format(day)),
                                  onDeleted: () =>
                                      setState(() => selected = null),
                                ),
                              Text(
                                [
                                  if (!allDates)
                                    DateFormat('EEEE, d MMMM').format(day),
                                  '${visits.length} ${visits.length == 1 ? "visit" : "visits"}',
                                ].join('  ·  '),
                                style: TextStyle(
                                  color: colors.onSurfaceVariant,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Material(
                                color: colors.secondaryContainer.withValues(
                                  alpha: .55,
                                ),
                                borderRadius: BorderRadius.circular(14),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () => context.push('/sync'),
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      12,
                                      0,
                                      4,
                                      0,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          service.paused ||
                                                  service.simulateFailure
                                              ? Icons.cloud_off_outlined
                                              : pending == 0
                                              ? Icons.cloud_done_outlined
                                              : Icons.cloud_upload_outlined,
                                          color: colors.primary,
                                          size: 21,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: AnimatedSwitcher(
                                            duration: const Duration(
                                              milliseconds: 200,
                                            ),
                                            child: Align(
                                              key: ValueKey((
                                                pending,
                                                service.syncing,
                                                service.paused,
                                                service.simulateFailure,
                                              )),
                                              alignment: Alignment.centerLeft,
                                              child: Text(
                                                service.paused
                                                    ? 'Sync paused · $pending pending'
                                                    : service.simulateFailure
                                                    ? 'Demo offline · $pending pending'
                                                    : service.syncing
                                                    ? 'Syncing…'
                                                    : pending > 0
                                                    ? '$pending pending'
                                                    : 'Sync center · Up to date',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        if (service.paused)
                                          TextButton(
                                            onPressed: service.togglePause,
                                            child: const Text('Resume'),
                                          )
                                        else if (pending > 0 &&
                                            !service.syncing &&
                                            !service.simulateFailure)
                                          TextButton(
                                            onPressed: () => service.sync(),
                                            child: const Text('Retry'),
                                          ),
                                        IconButton(
                                          tooltip: 'Sync center',
                                          onPressed: () =>
                                              context.push('/sync'),
                                          icon: const Icon(Icons.chevron_right),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              if (!allDates) ...[
                                const SizedBox(height: 14),
                                SizedBox(
                                  width: double.infinity,
                                  child: SegmentedButton<bool>(
                                    showSelectedIcon: false,
                                    segments: const [
                                      ButtonSegment(
                                        value: false,
                                        label: Text('Visits'),
                                        icon: Icon(Icons.view_agenda_outlined),
                                      ),
                                      ButtonSegment(
                                        value: true,
                                        label: Text('Journey'),
                                        icon: Icon(Icons.map_outlined),
                                      ),
                                    ],
                                    selected: {mapped},
                                    onSelectionChanged: (value) =>
                                        setState(() => mapped = value.first),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 14),
                              if (mapped && !allDates && visits.isNotEmpty)
                                JourneyView(visits),
                              if (visits.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 40,
                                  ),
                                  child: Center(
                                    child: Column(
                                      children: [
                                        Icon(
                                          searching
                                              ? Icons.manage_search
                                              : Icons.edit_calendar_outlined,
                                          size: 38,
                                          color: colors.primary,
                                        ),
                                        const SizedBox(height: 14),
                                        Text(
                                          searching
                                              ? 'No matching visits'
                                              : selected == null
                                              ? 'No visits yet'
                                              : 'No visits on this day',
                                          style: const TextStyle(
                                            fontSize: 21,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          searching
                                              ? 'Try another shop or note.'
                                              : selected == null
                                              ? 'Log your first shop to start today’s list.'
                                              : 'Choose another date to view visits.',
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      if (!mapped || allDates)
                        SliverList.builder(
                          itemCount: visits.length,
                          itemBuilder: (_, i) => PageWidth(
                            key: ValueKey(visits[i].id),
                            child: VisitCard(
                              visits[i],
                              allDates,
                              onPin: () =>
                                  toggleVisitPin(context, service, visits[i]),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                PageWidth(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () async {
                          final saved = await context.push<bool>('/log');
                          if (mounted && saved == true) {
                            setState(() {
                              selected = null;
                              mapped = false;
                              searching = false;
                              query = '';
                            });
                          }
                        },
                        icon: Icon(
                          service.draft == null ? Icons.add : Icons.edit_note,
                        ),
                        label: Text(
                          service.draft == null ? 'Log visit' : 'Resume draft',
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class PageWidth extends StatelessWidget {
  const PageWidth({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 660),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: child,
      ),
    ),
  );
}

class VisitCard extends StatelessWidget {
  const VisitCard(this.visit, this.showDay, {required this.onPin, super.key});
  final Visit visit;
  final bool showDay;
  final VoidCallback onPin;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final time = DateTime.fromMillisecondsSinceEpoch(visit.createdAt);
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 9),
      elevation: 0,
      color: visit.pinned
          ? Color.alphaBlend(
              colors.primary.withValues(alpha: .055),
              colors.surfaceContainerLowest,
            )
          : colors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: visit.pinned ? colors.primary : colors.outlineVariant,
        ),
      ),
      child: InkWell(
        onTap: () => context.push('/visit/${visit.id}'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 11, 6, 11),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      visit.shop,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: labelStyle.copyWith(
                        fontSize: 18,
                        letterSpacing: -.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            visit.outcome,
                            style: TextStyle(
                              color: colors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (visit.photo != null) ...[
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.photo_camera_outlined,
                            size: 16,
                            semanticLabel: 'Photo attached',
                          ),
                        ],
                        if (visit.latitude != null) ...[
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            semanticLabel: 'Location attached',
                          ),
                        ],
                      ],
                    ),
                    if (visit.note.isNotEmpty)
                      Text(
                        visit.note,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    const SizedBox(height: 5),
                    DefaultTextStyle(
                      style: Theme.of(context).textTheme.bodySmall!
                          .copyWith(color: colors.onSurfaceVariant),
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          Text(
                            (showDay
                                    ? DateFormat.yMMMd().add_jm()
                                    : DateFormat.jm())
                                .format(time),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                visit.synced
                                    ? Icons.cloud_done_outlined
                                    : Icons.schedule,
                                size: 15,
                                color: colors.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(visit.synced ? 'Synced' : 'Pending'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: visit.pinned ? 'Unpin visit' : 'Pin visit',
                onPressed: onPin,
                color: visit.pinned ? colors.primary : colors.onSurfaceVariant,
                icon: Icon(
                  visit.pinned ? Icons.push_pin : Icons.push_pin_outlined,
                  size: 21,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
