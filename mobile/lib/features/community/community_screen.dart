import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../citizen/citizen_data.dart';
import '../citizen/report_details_screen.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final resolved = CitizenReport.samples
        .where((r) => r.status == 'Completed' || r.status == 'Verified')
        .toList();

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: AppTheme.stone,
        appBar: AppBar(
          backgroundColor: AppTheme.stone,
          foregroundColor: AppTheme.graphite,
          elevation: 0,
          title: const Text(
            'Community',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22),
          ),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelColor: AppTheme.graphite,
            unselectedLabelColor: Color(0xFF6B6E68),
            indicatorColor: Color(0xFFE5A900),
            indicatorWeight: 3,
            tabs: [
              Tab(text: 'Resolved'),
              Tab(text: 'Fix Together'),
              Tab(text: 'Top Contributors'),
              Tab(text: 'Streaks'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _ResolvedTab(reports: resolved),
            const _FixTogetherTab(),
            const _TopContributorsTab(),
            const _StreaksTab(),
          ],
        ),
      ),
    );
  }
}

class _ResolvedTab extends StatelessWidget {
  const _ResolvedTab({required this.reports});
  final List<CitizenReport> reports;

  @override
  Widget build(BuildContext context) {
    if (reports.isEmpty) {
      return const Center(child: Text('No resolved road issues yet.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
      itemCount: reports.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final report = reports[index];
        return Card(
          color: Colors.white,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ReportDetailsScreen(report: report),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9E6DC),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.add_road,
                      color: AppTheme.graphite,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          report.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${report.area} • ${report.road}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppTheme.graphite.withValues(alpha: .7),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: Color(0xFF2E7D32),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${report.status} • ${report.id}',
                                style: const TextStyle(
                                  color: Color(0xFF2E7D32),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12.5,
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
            ),
          ),
        );
      },
    );
  }
}

class _FixTogetherTab extends StatelessWidget {
  const _FixTogetherTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF6D6),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE5A900)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: Color(0xFFE5A900),
                    child: Icon(Icons.volunteer_activism,
                        size: 16, color: AppTheme.graphite),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Community Road Drives',
                      style:
                          TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Join neighbors and civic crews to verify hazards, clear blocked drains, and document repaired streets.',
                style: TextStyle(
                  color: AppTheme.graphite.withValues(alpha: .8),
                  fontSize: 13.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Organized road drives near you',
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        const _DriveCard(
          title: 'F-7 Drainage & Curb Clearing',
          location: 'Jinnah Super Market Road, F-7',
          code: 'RDR-DRV-014 • 8 neighbors going',
          badge: 'This week',
          active: true,
        ),
        const SizedBox(height: 12),
        const _DriveCard(
          title: 'I-8 School Zone Marking Audit',
          location: 'Service Road East, I-8',
          code: 'RDR-DRV-009 • 14 attended',
          badge: 'Past',
          active: false,
        ),
      ],
    );
  }
}

class _DriveCard extends StatelessWidget {
  const _DriveCard({
    required this.title,
    required this.location,
    required this.code,
    required this.badge,
    required this.active,
  });

  final String title;
  final String location;
  final String code;
  final String badge;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: const Color(0xFFE9E6DC),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.groups, color: AppTheme.graphite),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: active
                              ? const Color(0xFFDDF3E4)
                              : const Color(0xFFECEAE4),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          badge,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: active
                                ? const Color(0xFF2E7D32)
                                : AppTheme.graphite,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(location, style: const TextStyle(fontSize: 13)),
                  const SizedBox(height: 2),
                  Text(
                    code,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.graphite.withValues(alpha: .65),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopContributorsTab extends StatelessWidget {
  const _TopContributorsTab();

  static const _leaders = [
    (name: '@haseeb_ahmad', tier: 'Community Reviewer', pts: '312 pts'),
    (name: '@abdul_mohiz', tier: 'Community Reviewer', pts: '245 pts'),
    (name: '@ammar_hassan', tier: 'Community Reviewer', pts: '198 pts'),
    (name: '@alyan_khan', tier: 'Trusted Contributor', pts: '164 pts'),
    (name: '@rafeeq_zaman', tier: 'Trusted Contributor', pts: '120 pts'),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
      itemCount: _leaders.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final item = _leaders[i];
        return ListTile(
          leading: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 22,
                child: Text(
                  '${i + 1}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                backgroundColor: const Color(0xFFE3DFD3),
                foregroundColor: AppTheme.graphite,
                child: Text(item.name.substring(1, 3).toUpperCase()),
              ),
            ],
          ),
          title: Text(item.name,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(item.tier),
          trailing: Text(item.pts,
              style: const TextStyle(fontWeight: FontWeight.w700)),
        );
      },
    );
  }
}

class _StreaksTab extends StatelessWidget {
  const _StreaksTab();

  static const _streaks = [
    (name: 'Anonymous contributor', days: '4 days', best: 'Best: 6 days'),
    (name: '@haseeb_ahmad', days: '3 days', best: 'Best: 5 days'),
    (name: '@ammar_hassan', days: '2 days', best: 'Best: 2 days'),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
      itemCount: _streaks.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final item = _streaks[i];
        return ListTile(
          leading: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 22,
                child: Text('${i + 1}',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 8),
              const CircleAvatar(
                backgroundColor: Color(0xFFE3DFD3),
                child: Icon(Icons.person, color: AppTheme.graphite),
              ),
            ],
          ),
          title: Text(item.name,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(item.best),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.local_fire_department,
                  color: Color(0xFFE65100), size: 18),
              const SizedBox(width: 4),
              Text(item.days,
                  style: const TextStyle(
                    color: Color(0xFFE65100),
                    fontWeight: FontWeight.w700,
                  )),
            ],
          ),
        );
      },
    );
  }
}
