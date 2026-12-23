import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/theme.dart';
import '../../core/data/raasta_store.dart';
import '../../core/widgets/raasta_icons.dart';
import '../citizen/citizen_data.dart';
import '../citizen/report_details_screen.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key, this.onNewReport});

  final VoidCallback? onNewReport;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: raastaStore,
      builder: (context, _) {
        final active = raastaStore.citizenReports
            .where((r) => r.status != 'Completed' && r.status != 'Rejected')
            .toList();
        final completed = raastaStore.citizenReports
            .where((r) => r.status == 'Completed')
            .toList();

        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: const Text(
                'Community Feed',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              bottom: TabBar(
                labelColor: AppTheme.lime,
                unselectedLabelColor: Colors.white70,
                indicatorColor: AppTheme.lime,
                indicatorWeight: 3,
                indicatorSize: TabBarIndicatorSize.tab,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                ),
                tabs: [
                  Tab(text: 'Active Issues (${active.length})'),
                  Tab(text: 'Completed (${completed.length})'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _CommunityReportList(
                  reports: active,
                  emptyTitle: 'No active community issues right now',
                  emptyDetail:
                      'Spot a new pothole, broken edge, or flooded lane? Report it so city crews can prioritize a fix.',
                  onAction: onNewReport,
                  actionLabel: 'Report road damage',
                  showSeverityFilter: true,
                ),
                _CommunityReportList(
                  reports: completed,
                  emptyTitle: 'No completed repairs yet',
                  emptyDetail:
                      'Completed road fixes will appear here once field crews close assigned tasks.',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CommunityReportList extends StatefulWidget {
  const _CommunityReportList({
    required this.reports,
    required this.emptyTitle,
    required this.emptyDetail,
    this.onAction,
    this.actionLabel,
    this.showSeverityFilter = false,
  });

  final List<CitizenReport> reports;
  final String emptyTitle;
  final String emptyDetail;
  final VoidCallback? onAction;
  final String? actionLabel;
  final bool showSeverityFilter;

  @override
  State<_CommunityReportList> createState() => _CommunityReportListState();
}

class _CommunityReportListState extends State<_CommunityReportList> {
  String _selectedSeverity = 'All';

  static const _severities = ['All', 'Critical', 'High', 'Medium', 'Low'];

  List<CitizenReport> get _filteredReports {
    if (!widget.showSeverityFilter || _selectedSeverity == 'All') {
      return widget.reports;
    }
    return widget.reports
        .where(
            (r) => r.severity.toLowerCase() == _selectedSeverity.toLowerCase())
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom + 108;
    final dark = AppTheme.isDark(context);

    if (widget.reports.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.fromLTRB(28, 24, 28, bottomInset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RaastaLottieBadge(
                assetPath: widget.showSeverityFilter
                    ? 'assets/animations/live_radar.json'
                    : 'assets/animations/report_success.json',
                size: 84,
                repeat: widget.showSeverityFilter,
              ),
              const SizedBox(height: 10),
              Text(
                widget.emptyTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                widget.emptyDetail,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.mutedText(context)),
              ),
              if (widget.onAction != null && widget.actionLabel != null) ...[
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: widget.onAction,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(widget.actionLabel!),
                ),
              ],
            ],
          ),
        ),
      );
    }

    final items = _filteredReports;

    return RefreshIndicator(
      onRefresh: () => raastaStore.syncLiveReports(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (widget.showSeverityFilter)
            SliverToBoxAdapter(
              child: SizedBox(
                height: 54,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  scrollDirection: Axis.horizontal,
                  itemCount: _severities.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final sev = _severities[i];
                    final selected = _selectedSeverity == sev;
                    return FilterChip(
                      label: Text(sev),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: AppTheme.lime,
                      labelStyle: TextStyle(
                        fontSize: 12.5,
                        fontWeight:
                            selected ? FontWeight.w800 : FontWeight.w600,
                        color: selected
                            ? AppTheme.graphite
                            : (dark ? AppTheme.stone : AppTheme.graphite),
                      ),
                      onSelected: (_) =>
                          setState(() => _selectedSeverity = sev),
                    );
                  },
                ),
              ),
            ),
          if (items.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(28, 24, 28, bottomInset),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.filter_list_off_rounded,
                        size: 36,
                        color: AppTheme.mutedText(context),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'No $_selectedSeverity severity issues',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () =>
                            setState(() => _selectedSeverity = 'All'),
                        child: const Text('Show all issues'),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, bottomInset),
              sliver: SliverList.separated(
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) => _CommunityReportCard(
                  report: items[index],
                  dark: dark,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CommunityReportCard extends StatelessWidget {
  const _CommunityReportCard({
    required this.report,
    required this.dark,
  });

  final CitizenReport report;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final statusColor = reportStatusColor(report.status, dark: dark);
    final severityColor = AppTheme.severityColor(report.severity);
    final muted = AppTheme.mutedText(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ReportDetailsScreen(report: report),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: severityColor.withValues(alpha: dark ? 0.2 : 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      RaastaIcons.categoryIcon(report.category, report.title),
                      color: severityColor,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                report.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _relativeTime(report.date),
                              style: TextStyle(
                                color: muted,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Icon(
                              LucideIcons.mapPin,
                              size: 13.5,
                              color: muted,
                            ),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                '${report.area} • ${report.road}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: muted,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (report.description.trim().isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  report.description.trim(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: dark
                        ? AppTheme.stone.withValues(alpha: 0.85)
                        : AppTheme.graphite.withValues(alpha: 0.82),
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  _MetaPill(
                    label: '${report.severity} severity',
                    color: severityColor,
                    showDot: true,
                    dark: dark,
                  ),
                  const SizedBox(width: 8),
                  _MetaPill(
                    label: report.status,
                    color: statusColor,
                    dark: dark,
                  ),
                  const Spacer(),
                  Icon(
                    LucideIcons.chevronRight,
                    size: 15,
                    color: muted,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _relativeTime(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.label,
    required this.color,
    required this.dark,
    this.showDot = false,
  });

  final String label;
  final Color color;
  final bool dark;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: dark ? 0.2 : 0.11),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
