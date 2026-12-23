import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/data/raasta_store.dart';
import 'citizen_data.dart';
import 'report_details_screen.dart';

class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({
    super.key,
    this.onReportChanged,
    this.showHeader = true,
  });
  final VoidCallback? onReportChanged;
  final bool showHeader;

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  String _filter = 'All';
  final _filters = const [
    'All',
    'Submitted',
    'Verified',
    'Assigned',
    'In Progress',
    'Completed',
    'Rejected',
  ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return ListenableBuilder(
      listenable: raastaStore,
      builder: (context, _) {
        final all = raastaStore.citizenReports;
        final reports = _filter == 'All'
            ? all
            : all.where((r) => r.status == _filter).toList();

        return ListView(
          padding: EdgeInsets.fromLTRB(
            width < 600 ? 20 : 36,
            widget.showHeader ? 26 : 16,
            width < 600 ? 20 : 36,
            36,
          ),
          children: [
            if (widget.showHeader) ...[
              Text(
                'My reports',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 5),
            ],
            Text(
              '${all.length} tracked road ${all.length == 1 ? 'report' : 'reports'}',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppTheme.mutedText(context)),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < _filters.length; i++)
                    Padding(
                      padding: EdgeInsets.only(
                        right: i == _filters.length - 1 ? 0 : 8,
                      ),
                      child: ChoiceChip(
                        label: Text(_filters[i]),
                        selected: _filter == _filters[i],
                        onSelected: (_) =>
                            setState(() => _filter = _filters[i]),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (reports.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(
                        'No $_filter reports right now.',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      if (_filter != 'All')
                        TextButton(
                          onPressed: () => setState(() => _filter = 'All'),
                          child: const Text('Show all reports'),
                        ),
                    ],
                  ),
                ),
              )
            else
              for (final report in reports)
                ReportListTile(
                  report: report,
                  onTap: () async {
                    await openReportDetails(context, report);
                    if (mounted) {
                      setState(() {});
                      widget.onReportChanged?.call();
                    }
                  },
                ),
          ],
        );
      },
    );
  }
}

class ReportListTile extends StatelessWidget {
  const ReportListTile({super.key, required this.report, required this.onTap});
  final CitizenReport report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppTheme.lime.withValues(alpha: .5),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.report_problem_outlined,
                    color: AppTheme.graphite,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        report.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${report.area} • ${report.road}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppTheme.mutedText(context)),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 7,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _StatusBadge(status: report.status),
                          Text(
                            report.id,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(color: AppTheme.mutedText(context)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      );
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final color = reportStatusColor(status, dark: AppTheme.isDark(context));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

Future<void> openReportDetails(BuildContext context, CitizenReport report) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => ReportDetailsScreen(report: report)),
    );
