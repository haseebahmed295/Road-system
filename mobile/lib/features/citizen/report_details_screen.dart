import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../app/theme.dart';
import '../../core/data/raasta_store.dart';
import '../map/osm_map_widget.dart';
import 'citizen_data.dart';

class ReportDetailsScreen extends StatelessWidget {
  const ReportDetailsScreen({super.key, required this.report});
  final CitizenReport report;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: raastaStore,
      builder: (context, _) {
        final current = raastaStore.findCitizenReport(report.id) ?? report;
        final isSaved = raastaStore.isBookmarked(current.id);
        final coords = current.latitude != null && current.longitude != null
            ? LatLng(current.latitude!, current.longitude!)
            : islamabadAreaCenters[current.area];

        return PopScope(
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
            }
          },
          child: Scaffold(
          appBar: AppBar(
            title: const Text('Report details'),
            actions: [
              IconButton(
                tooltip: isSaved ? 'Remove bookmark' : 'Save report',
                icon: Icon(
                  isSaved ? Icons.bookmark : Icons.bookmark_border,
                  color: isSaved ? AppTheme.lime : null,
                ),
                onPressed: () {
                  raastaStore.toggleBookmark(current.id);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 2),
                        content: Text(
                          isSaved
                              ? 'Removed ${current.id} from Saved.'
                              : 'Saved ${current.id} to your profile.',
                        ),
                      ),
                    );
                },
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (coords != null)
                  OsmPinPickerMap(
                    selectedLocation: coords,
                    focusCenter: coords,
                    height: 210,
                    readOnly: true,
                  )
                else
                  Container(
                    height: 140,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceSubtle(context),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Center(
                      child: Text(
                        '${current.area}, Islamabad',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                const SizedBox(height: 18),
                Text(
                  current.title,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      current.id,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: AppTheme.mutedText(context),
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      tooltip: 'Copy report ID',
                      icon: const Icon(Icons.copy_outlined, size: 18),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: current.id));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Copied ${current.id}')),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _StatusSummary(status: current.status),
                const SizedBox(height: 22),
                Text(
                  'Report information',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                Card(
                  child: Column(
                    children: [
                      _InfoRow(label: 'Category', value: current.category),
                      const Divider(height: 1),
                      _InfoRow(label: 'Area', value: current.area),
                      const Divider(height: 1),
                      _InfoRow(label: 'Road', value: current.road),
                      const Divider(height: 1),
                      _InfoRow(label: 'Severity', value: current.severity),
                      const Divider(height: 1),
                      _InfoRow(label: 'Submitted', value: _date(current.date)),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Description',
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 7),
                        Text(current.description),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'Status timeline',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                _Timeline(report: current),
              ],
            ),
          ),
        ),
        );
      },
    );
  }
}

class _StatusSummary extends StatelessWidget {
  const _StatusSummary({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final accent = reportStatusColor(status, dark: dark);

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: dark ? 0.2 : 0.12),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: accent.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(
            status == 'Rejected'
                ? Icons.cancel_outlined
                : status == 'Completed'
                    ? Icons.check_circle_outline
                    : Icons.track_changes,
            color: accent,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Current status',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.mutedText(context),
                  ),
                ),
                Text(
                  status,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            SizedBox(
              width: 95,
              child: Text(
                label,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppTheme.mutedText(context)),
              ),
            ),
            Expanded(
              child: Text(
                value,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      );
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.report});
  final CitizenReport report;

  @override
  Widget build(BuildContext context) {
    final s = report.status;
    if (s == 'Rejected') {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              _TimelineItem(
                title: 'Report submitted',
                detail: 'Your report was received',
                active: true,
                last: false,
              ),
              _TimelineItem(
                title: 'Closed as rejected or duplicate',
                detail:
                    'An administrator reviewed and closed this report so crews avoid duplicate dispatch.',
                active: true,
                last: true,
                isError: true,
              ),
            ],
          ),
        ),
      );
    }

    final verified = s == 'Verified' ||
        s == 'Assigned' ||
        s == 'In Progress' ||
        s == 'Completed';
    final assigned = s == 'Assigned' || s == 'In Progress' || s == 'Completed';
    final inProgress = s == 'In Progress' || s == 'Completed';
    final completed = s == 'Completed';

    final stages = [
      ('Report submitted', 'Your report was received', true),
      (
        'Verified by road team',
        verified
            ? 'Severity and location were confirmed'
            : 'Waiting for administrator review',
        verified,
      ),
      (
        'Crew assigned',
        assigned
            ? 'A repair crew was scheduled for this location'
            : 'Pending supervisor dispatch',
        assigned,
      ),
      (
        'Repair in progress',
        inProgress
            ? 'Field crew is working on the road damage'
            : 'Work has not started yet',
        inProgress,
      ),
      (
        'Completed',
        completed
            ? 'The reported damage was repaired'
            : 'Pending final completion update',
        completed,
      ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            for (var i = 0; i < stages.length; i++)
              _TimelineItem(
                title: stages[i].$1,
                detail: stages[i].$2,
                active: stages[i].$3,
                last: i == stages.length - 1,
              ),
          ],
        ),
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.title,
    required this.detail,
    required this.active,
    required this.last,
    this.isError = false,
  });
  final String title;
  final String detail;
  final bool active;
  final bool last;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final activeColor = isError
        ? AppTheme.dangerColor(context)
        : (dark ? AppTheme.lime : AppTheme.graphite);
    final inactiveColor = AppTheme.mutedText(context).withValues(alpha: .55);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Icon(
                  isError
                      ? Icons.cancel
                      : active
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                  size: 20,
                  color: active ? activeColor : inactiveColor,
                ),
                if (!last)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: Theme.of(context).dividerColor,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    detail,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppTheme.mutedText(context)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _date(DateTime date) => '${date.day} ${_month(date.month)} ${date.year}';
String _month(int month) => const [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ][month - 1];
