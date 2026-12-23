import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/data/raasta_store.dart';
import '../auth/auth_service.dart';
import '../citizen/citizen_data.dart';
import '../citizen/report_details_screen.dart';
import '../operations/operations_data.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.onReportChanged,
    this.session,
    this.themeMode = ThemeMode.light,
    this.onToggleTheme,
    this.workspaceNames = const [],
    this.onSelectWorkspace,
    this.onSignOut,
  });

  final VoidCallback onReportChanged;
  final AuthSession? session;
  final ThemeMode themeMode;
  final VoidCallback? onToggleTheme;
  final List<String> workspaceNames;
  final ValueChanged<String>? onSelectWorkspace;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final activeSession = session ?? AuthService.currentSession;
    final displayName = activeSession?.fullName.trim().isNotEmpty == true
        ? activeSession!.fullName
        : 'Demo Citizen';
    final displaySubtitle = activeSession != null
        ? '${activeSession.email} • Islamabad'
        : 'Local preview session • Islamabad';
    final roleBadge = activeSession == null || activeSession.isDemo
        ? 'Demo Mode'
        : AdminUserAccount.formatRole(activeSession.role);

    return ListenableBuilder(
      listenable: raastaStore,
      builder: (context, _) {
        final reports = raastaStore.citizenReports;
        final inProgressCount = reports
            .where((r) => r.status == 'In Progress' || r.status == 'Assigned')
            .length;
        final completedCount =
            reports.where((r) => r.status == 'Completed').length;
        final savedReports = raastaStore.bookmarkedReports;
        final bottomInset = MediaQuery.paddingOf(context).bottom + 108;

        return DefaultTabController(
          length: 3,
          child: Scaffold(
            body: NestedScrollView(
              headerSliverBuilder: (context, _) => [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(20, 20, 12, 20),
                        color: dark ? AppTheme.darkSurface : AppTheme.graphite,
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: AppTheme.stone,
                              child: Text(
                                _initials(displayName),
                                style: const TextStyle(
                                  color: AppTheme.graphite,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    displaySubtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: .85),
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.lime,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      roleBadge,
                                      style: const TextStyle(
                                        color: AppTheme.graphite,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (onToggleTheme != null)
                              IconButton(
                                tooltip: dark
                                    ? 'Switch to light mode'
                                    : 'Switch to dark mode',
                                icon: Icon(
                                  dark
                                      ? Icons.light_mode_outlined
                                      : Icons.dark_mode_outlined,
                                  color: Colors.white,
                                ),
                                onPressed: onToggleTheme,
                              ),
                            if (onSignOut != null)
                              IconButton(
                                tooltip: 'Sign out',
                                icon:
                                    const Icon(Icons.logout, color: Colors.white),
                                onPressed: onSignOut,
                              ),
                          ],
                        ),
                      ),
                      if (workspaceNames.isNotEmpty && onSelectWorkspace != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Staff workspaces',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      for (final name in workspaceNames)
                                        ActionChip(
                                          avatar: Icon(
                                            name == 'Admin'
                                                ? Icons.fact_check_outlined
                                                : name == 'Supervisor'
                                                    ? Icons
                                                        .assignment_ind_outlined
                                                    : name == 'Repair Team'
                                                        ? Icons
                                                            .construction_outlined
                                                        : Icons
                                                            .insights_outlined,
                                            size: 18,
                                          ),
                                          label: Text(name),
                                          onPressed: () =>
                                              onSelectWorkspace!(name),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: _StatTile(
                                value: '${reports.length}',
                                label: 'Tracked',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _StatTile(
                                value: '$inProgressCount',
                                label: 'In progress',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _StatTile(
                                value: '$completedCount',
                                label: 'Completed',
                              ),
                            ),
                          ],
                        ),
                      ),
                      TabBar(
                        labelColor: dark ? AppTheme.lime : AppTheme.graphite,
                        unselectedLabelColor: AppTheme.mutedText(context),
                        indicatorColor:
                            dark ? AppTheme.lime : AppTheme.severityLow,
                        indicatorWeight: 3,
                        tabs: [
                          const Tab(text: 'My Reports'),
                          Tab(
                            text: savedReports.isEmpty
                                ? 'Saved'
                                : 'Saved (${savedReports.length})',
                          ),
                          const Tab(text: 'Impact'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              body: TabBarView(
                children: [
                  _ReportListTab(
                    reports: reports,
                    bottomInset: bottomInset,
                    emptyTitle: 'No reports yet',
                    emptyDetail:
                        'Use the + button below to submit your first road damage report.',
                    onReportChanged: onReportChanged,
                  ),
                  _ReportListTab(
                    reports: savedReports,
                    bottomInset: bottomInset,
                    emptyTitle: 'No saved reports yet',
                    emptyDetail:
                        'Open any road issue and tap the bookmark icon in the top bar to save it here.',
                    onReportChanged: onReportChanged,
                  ),
                  _ImpactTab(
                    totalReports: reports.length,
                    completedCount: completedCount,
                    inProgressCount: inProgressCount,
                    bottomInset: bottomInset,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'RC';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Theme.of(context).dividerColor,
        ),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.mutedText(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportListTab extends StatelessWidget {
  const _ReportListTab({
    required this.reports,
    required this.bottomInset,
    required this.emptyTitle,
    required this.emptyDetail,
    required this.onReportChanged,
  });

  final List<CitizenReport> reports;
  final double bottomInset;
  final String emptyTitle;
  final String emptyDetail;
  final VoidCallback onReportChanged;

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);

    if (reports.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.fromLTRB(28, 24, 28, bottomInset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.bookmark_border,
                size: 36,
                color: AppTheme.mutedText(context),
              ),
              const SizedBox(height: 10),
              Text(
                emptyTitle,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                emptyDetail,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.mutedText(context)),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(16, 14, 16, bottomInset),
      children: [
        for (final report in reports) ...[
          Card(
            child: ListTile(
              title: Text(
                report.title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text('${report.id} • ${report.area} • ${report.road}'),
              trailing: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: reportStatusColor(report.status, dark: dark)
                      .withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  report.status,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: reportStatusColor(report.status, dark: dark),
                  ),
                ),
              ),
              onTap: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ReportDetailsScreen(report: report),
                  ),
                );
                onReportChanged();
              },
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _ImpactTab extends StatelessWidget {
  const _ImpactTab({
    required this.totalReports,
    required this.completedCount,
    required this.inProgressCount,
    required this.bottomInset,
  });
  final int totalReports;
  final int completedCount;
  final int inProgressCount;
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    return ListView(
      padding: EdgeInsets.fromLTRB(16, 16, 16, bottomInset),
      children: [
        Card(
          child: ListTile(
            leading: Icon(
              Icons.check_circle_outline,
              color: AppTheme.statusColor('completed', dark: dark),
            ),
            title: const Text(
              'Completed road repairs',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              '$completedCount of $totalReports tracked issues have been repaired.',
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: ListTile(
            leading: Icon(
              Icons.construction_outlined,
              color: AppTheme.statusColor('in_progress', dark: dark),
            ),
            title: const Text(
              'Active crew dispatches',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              '$inProgressCount issues are currently assigned or under repair.',
            ),
          ),
        ),
      ],
    );
  }
}
