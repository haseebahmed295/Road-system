import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/theme.dart';
import '../../core/data/raasta_store.dart';
import '../../core/widgets/raasta_icons.dart';
import '../auth/auth_service.dart';
import '../community/community_screen.dart';
import '../map/osm_map_widget.dart';
import '../profile/profile_screen.dart';
import 'citizen_data.dart';
import 'my_reports_screen.dart';
import 'report_details_screen.dart';
import 'report_wizard_screen.dart';

class CitizenHubScreen extends StatefulWidget {
  const CitizenHubScreen({
    super.key,
    this.session,
    this.themeMode = ThemeMode.light,
    this.onToggleTheme,
    this.workspaceNames = const [],
    this.onSelectWorkspace,
    this.onSignOut,
  });

  final AuthSession? session;
  final ThemeMode themeMode;
  final VoidCallback? onToggleTheme;
  final List<String> workspaceNames;
  final ValueChanged<String>? onSelectWorkspace;
  final VoidCallback? onSignOut;

  @override
  State<CitizenHubScreen> createState() => _CitizenHubScreenState();
}

class _CitizenHubScreenState extends State<CitizenHubScreen> {
  // 0: Home, 1: Map, 2: Community, 3: Profile (center '+' opens ReportWizardScreen)
  int _tab = 0;
  bool _showTip = true;

  @override
  void initState() {
    super.initState();
    raastaStore.syncLiveReports(accessToken: widget.session?.accessToken);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: raastaStore,
      builder: (context, _) {
        final reports = raastaStore.citizenReports;
        final page = switch (_tab) {
          0 => _HomeFeed(
              reports: reports,
              isSyncing: raastaStore.isSyncing,
              syncError: raastaStore.syncError,
              isLiveConnected: raastaStore.isLiveConnected,
              showTip: _showTip,
              onDismissTip: () => setState(() => _showTip = false),
              onRefresh: () => raastaStore.syncLiveReports(
                accessToken: widget.session?.accessToken,
              ),
              onNewReport: _newReport,
              onSeeAll: _openAllReports,
              onOpenReport: _openReportDetails,
              onOpenProfile: () => setState(() => _tab = 3),
            ),
          1 => OsmReportsOverviewMap(
              reports: reports,
              onReportTap: _showReportPreview,
            ),
          2 => CommunityScreen(onNewReport: _newReport),
          _ => ProfileScreen(
              session: widget.session,
              themeMode: widget.themeMode,
              onToggleTheme: widget.onToggleTheme,
              onReportChanged: () => setState(() {}),
              workspaceNames: widget.workspaceNames,
              onSelectWorkspace: widget.onSelectWorkspace,
              onSignOut: widget.onSignOut,
            ),
        };

        return Scaffold(
          extendBody: true,
          body: Stack(
            children: [
              Positioned.fill(child: SafeArea(bottom: false, child: page)),
              Positioned(
                left: 16,
                right: 16,
                bottom: 14,
                child: SafeArea(
                  top: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: _FloatingPillNavBar(
                        selectedTab: _tab,
                        onSelectTab: (index) => setState(() => _tab = index),
                        onPlusTap: _newReport,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _newReport() async {
    final created = await Navigator.of(context).push<CitizenReport>(
      MaterialPageRoute(
        builder: (_) => ReportWizardScreen(session: widget.session),
      ),
    );
    if (created != null && mounted) {
      setState(() => _tab = 1);
      final bottomMargin = MediaQuery.paddingOf(context).bottom + 98;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.fromLTRB(16, 0, 16, bottomMargin),
          content: Text('Report ${created.id} saved and pinned on map.'),
        ),
      );
    }
  }

  void _openAllReports() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('My reports')),
          body: MyReportsScreen(
            showHeader: false,
            onReportChanged: () => setState(() {}),
          ),
        ),
      ),
    );
  }

  Future<void> _openReportDetails(CitizenReport report) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ReportDetailsScreen(report: report)),
    );
    if (mounted) setState(() {});
  }

  void _showReportPreview(CitizenReport report) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                report.id,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppTheme.mutedText(context),
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                report.title,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text('${report.area} • ${report.road}'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(label: Text(report.category)),
                  Chip(label: Text('Severity: ${report.severity}')),
                  Chip(label: Text(report.status)),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _openReportDetails(report);
                  },
                  child: const Text('Open report details'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FloatingPillNavBar extends StatelessWidget {
  const _FloatingPillNavBar({
    required this.selectedTab,
    required this.onSelectTab,
    required this.onPlusTap,
  });

  final int selectedTab;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onPlusTap;

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    return SizedBox(
      height: 76,
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: dark ? AppTheme.darkSurface : Colors.white,
              borderRadius: BorderRadius.circular(32),
              border: dark
                  ? Border.all(color: AppTheme.stone.withValues(alpha: 0.14))
                  : null,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: dark ? .35 : .12),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: _NavItem(
                    icon: LucideIcons.house,
                    activeIcon: LucideIcons.house,
                    label: 'Home',
                    selected: selectedTab == 0,
                    onTap: () => onSelectTab(0),
                  ),
                ),
                Expanded(
                  child: _NavItem(
                    icon: LucideIcons.map,
                    activeIcon: LucideIcons.mapPin,
                    label: 'Map',
                    selected: selectedTab == 1,
                    onTap: () => onSelectTab(1),
                  ),
                ),
                const SizedBox(width: 64),
                Expanded(
                  child: _NavItem(
                    icon: LucideIcons.users,
                    activeIcon: LucideIcons.users,
                    label: 'Community',
                    selected: selectedTab == 2,
                    onTap: () => onSelectTab(2),
                  ),
                ),
                Expanded(
                  child: _NavItem(
                    icon: LucideIcons.circleUserRound,
                    activeIcon: LucideIcons.circleUserRound,
                    label: 'Profile',
                    selected: selectedTab == 3,
                    onTap: () => onSelectTab(3),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            child: Semantics(
              button: true,
              label: 'Report road damage',
              child: Tooltip(
                message: 'Report road damage',
                child: Material(
                  color: AppTheme.lime,
                  shape: const CircleBorder(),
                  elevation: 6,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onPlusTap,
                    child: const SizedBox(
                      width: 56,
                      height: 56,
                      child: Icon(
                        LucideIcons.plus,
                        color: AppTheme.graphite,
                        size: 26,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final selectedColor = dark ? AppTheme.lime : AppTheme.graphite;
    final unselectedColor = AppTheme.mutedText(context);
    final color = selected ? selectedColor : unselectedColor;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedNavIcon(
                    icon: icon,
                    activeIcon: activeIcon,
                    selected: selected,
                    color: color,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeFeed extends StatelessWidget {
  const _HomeFeed({
    required this.reports,
    required this.isSyncing,
    required this.syncError,
    required this.isLiveConnected,
    required this.showTip,
    required this.onDismissTip,
    required this.onRefresh,
    required this.onNewReport,
    required this.onSeeAll,
    required this.onOpenReport,
    required this.onOpenProfile,
  });

  final List<CitizenReport> reports;
  final bool isSyncing;
  final String? syncError;
  final bool isLiveConnected;
  final bool showTip;
  final VoidCallback onDismissTip;
  final Future<void> Function() onRefresh;
  final VoidCallback onNewReport;
  final VoidCallback onSeeAll;
  final ValueChanged<CitizenReport> onOpenReport;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom + 108;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: EdgeInsets.only(bottom: bottomInset),
        children: [
          SizedBox(
            height: 300,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/branding/rdrps_hero.png',
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  cacheWidth: 1200,
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.56),
                        Colors.black.withValues(alpha: 0.18),
                        Colors.black.withValues(alpha: 0.78),
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _HeroCircleButton(
                            icon: Icons.person_outline_rounded,
                            tooltip: 'Profile',
                            onTap: onOpenProfile,
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(7),
                                    child: Image.asset(
                                      'assets/branding/rdrps_logo.png',
                                      width: 24,
                                      height: 24,
                                      cacheWidth: 96,
                                      cacheHeight: 96,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                  const Text(
                                    'RaastaCare',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.4,
                                      shadows: [
                                        Shadow(
                                          color: Colors.black54,
                                          blurRadius: 8,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Container(
                                width: 68,
                                height: 3,
                                decoration: BoxDecoration(
                                  color: AppTheme.lime,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ],
                          ),
                          _HeroCircleButton(
                            icon: Icons.list_alt_rounded,
                            tooltip: 'All reports',
                            showDot: isLiveConnected,
                            onTap: onSeeAll,
                          ),
                        ],
                      ),
                      const Spacer(),
                      const Text.rich(
                        TextSpan(
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                            shadows: [
                              Shadow(
                                color: Colors.black54,
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          children: [
                            TextSpan(
                              text: 'Safer roads ',
                              style: TextStyle(color: Colors.white),
                            ),
                            TextSpan(
                              text: 'start here.',
                              style: TextStyle(color: AppTheme.lime),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: onNewReport,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.lime,
                            foregroundColor: AppTheme.graphite,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          child: const Text(
                            'Report road damage',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (isSyncing) const LinearProgressIndicator(minHeight: 3),
          if (syncError != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.cloud_off_outlined,
                        color: AppTheme.dangerColor(context),
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(syncError!)),
                      TextButton(
                        onPressed: onRefresh,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (showTip)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 14),
                decoration: BoxDecoration(
                  color: dark
                      ? AppTheme.darkSurface
                      : const Color(0xFFEAF3D0),
                  borderRadius: BorderRadius.circular(16),
                  border: dark
                      ? Border.all(
                          color: AppTheme.lime.withValues(alpha: 0.35),
                        )
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.lightbulb_outline,
                          color: dark ? AppTheme.lime : AppTheme.severityLow,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Tip of the day',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: onDismissTip,
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 44),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          child: const Text('Hide'),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: Text(
                        'Spot a pothole or broken manhole? Pin it on the map and attach a photo so crews can prioritize it faster.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Expanded(
                  child: Text(
                    'Recent Issues',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                ),
                TextButton(
                  onPressed: onSeeAll,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    minimumSize: const Size(0, 36),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('See all'),
                ),
              ],
            ),
          ),
          if (reports.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.add_road,
                        size: 36,
                        color: AppTheme.mutedText(context),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'No road issues reported yet',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Submit a road defect to help Islamabad crews prioritize repairs.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppTheme.mutedText(context)),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: onNewReport,
                        child: const Text('Report road damage'),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            for (final report in reports)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => onOpenReport(report),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceSubtle(context),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.add_road,
                              color: dark ? AppTheme.stone : AppTheme.graphite,
                              size: 28,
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
                                    color: AppTheme.mutedText(context),
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${report.status} • ${report.severity} severity',
                                  style: TextStyle(
                                    color: reportStatusColor(
                                      report.status,
                                      dark: dark,
                                    ),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            color: AppTheme.mutedText(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _HeroCircleButton extends StatelessWidget {
  const _HeroCircleButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.showDot = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.black.withValues(alpha: 0.42),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.4),
                width: 1,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 22),
                if (showDot)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppTheme.lime,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
