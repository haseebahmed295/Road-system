import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../app/theme.dart';
import '../../core/data/raasta_store.dart';
import '../auth/auth_service.dart';
import '../citizen/citizen_data.dart';
import '../map/osm_map_widget.dart';
import 'operations_data.dart';

class OperationsWorkspace extends StatelessWidget {
  const OperationsWorkspace({
    super.key,
    required this.role,
    this.session,
    this.themeMode = ThemeMode.light,
    this.onToggleTheme,
    this.onSignOut,
  });

  final String role;
  final AuthSession? session;
  final ThemeMode themeMode;
  final VoidCallback? onToggleTheme;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    final dark = themeMode == ThemeMode.dark;
    final activeSession = session ?? AuthService.currentSession;
    final subtitleTag = activeSession == null || activeSession.isDemo
        ? 'Demo Mode'
        : activeSession.fullName;

    final body = switch (role) {
      'Admin' => const _AdminWorkspace(),
      'Supervisor' => const _SupervisorWorkspace(),
      'Repair Team' => _CrewWorkspace(lockedTeam: session?.teamName),
      _ => const _PlannerWorkspace(),
    };

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              role,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            Text(
              subtitleTag,
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.stone.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
        actions: [
          if (onToggleTheme != null)
            IconButton(
              tooltip: dark ? 'Switch to light mode' : 'Switch to dark mode',
              icon: Icon(
                dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              ),
              onPressed: onToggleTheme,
            ),
          if (onSignOut != null)
            IconButton(
              tooltip: 'Sign out',
              icon: const Icon(Icons.logout),
              onPressed: onSignOut,
            ),
        ],
      ),
      body: body,
    );
  }
}

class _WorkspaceFrame extends StatelessWidget {
  const _WorkspaceFrame({
    required this.title,
    required this.subtitle,
    required this.children,
  });
  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        width < 600 ? 16 : 32,
        20,
        width < 600 ? 16 : 32,
        36,
      ),
      children: [
        Text(
          title,
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: AppTheme.mutedText(context)),
        ),
        const SizedBox(height: 18),
        ...children,
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.values});
  final List<({String label, String value, IconData icon})> values;

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, constraints) {
        final count = constraints.maxWidth > 900
            ? values.length
            : constraints.maxWidth > 520
                ? 2
                : 1;
        final width = (constraints.maxWidth - (count - 1) * 10) / count;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final item in values)
              SizedBox(
                width: width,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Row(
                      children: [
                        Icon(item.icon),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item.label,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: AppTheme.mutedText(context)),
                          ),
                        ),
                        Text(
                          item.value,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      });
}

class _AdminWorkspace extends StatefulWidget {
  const _AdminWorkspace();

  @override
  State<_AdminWorkspace> createState() => _AdminWorkspaceState();
}

class _AdminWorkspaceState extends State<_AdminWorkspace> {
  int _section = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: raastaStore,
      builder: (context, _) {
        final pending = raastaStore.workItems
            .where((item) => item.status == 'Pending Review')
            .toList();
        final verifiedCount = raastaStore.workItems
            .where((i) =>
                i.status == 'Verified' ||
                i.status == 'Assigned' ||
                i.status == 'In Progress' ||
                i.status == 'Completed')
            .length;

        return _WorkspaceFrame(
      title: 'Verification queue',
      subtitle:
          'Review incoming reports, manage staff roles, adjust area weights, and maintain repair teams.',
      children: [
        _StatsRow(values: [
          (
            label: 'Awaiting review',
            value: '${pending.length}',
            icon: Icons.rate_review_outlined,
          ),
          (
            label: 'Verified reports',
            value: '$verifiedCount',
            icon: Icons.verified_outlined,
          ),
          (
            label: 'Users',
            value: '${AdminUserAccount.users.length}',
            icon: Icons.people_outline,
          ),
          (
            label: 'Active teams',
            value:
                '${RepairTeamRecord.records.where((t) => t.isActive).length}',
            icon: Icons.construction_outlined,
          ),
        ]),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Verification Queue'),
              selected: _section == 0,
              onSelected: (_) => setState(() => _section = 0),
            ),
            ChoiceChip(
              label: const Text('Users & Roles'),
              selected: _section == 1,
              onSelected: (_) => setState(() => _section = 1),
            ),
            ChoiceChip(
              label: const Text('Areas & Weights'),
              selected: _section == 2,
              onSelected: (_) => setState(() => _section = 2),
            ),
            ChoiceChip(
              label: const Text('Repair Teams'),
              selected: _section == 3,
              onSelected: (_) => setState(() => _section = 3),
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (_section == 0) ...[
          for (final item in pending) _AdminReportCard(item: item),
          if (pending.isEmpty)
            const _EmptyMessage(
              icon: Icons.task_alt,
              text: 'All caught up. No pending reports need verification.',
            ),
        ] else if (_section == 1) ...[
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: () => _openInviteUserDialog(context),
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Add / Invite Staff'),
            ),
          ),
          const SizedBox(height: 12),
          for (final user in AdminUserAccount.users)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.fullName,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          user.email,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: AppTheme.mutedText(context)),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        DropdownButton<String>(
                          value: user.role,
                          items: [
                            for (final r in AdminUserAccount.availableRoles)
                              DropdownMenuItem(
                                value: r,
                                child: Text(AdminUserAccount.formatRole(r)),
                              ),
                          ],
                          onChanged: (next) {
                            if (next == null) return;
                            setState(() {
                              user.role = next;
                              if (next != 'crew') {
                                user.teamName = null;
                              } else {
                                user.teamName ??=
                                    RepairTeamRecord.records.first.name;
                              }
                            });
                          },
                        ),
                        if (user.role == 'crew')
                          DropdownButton<String>(
                            value: RepairTeamRecord.records
                                    .any((t) => t.name == user.teamName)
                                ? user.teamName
                                : RepairTeamRecord.records.first.name,
                            items: [
                              for (final t in RepairTeamRecord.records)
                                DropdownMenuItem(
                                  value: t.name,
                                  child: Text(t.name),
                                ),
                            ],
                            onChanged: (team) {
                              if (team == null) return;
                              setState(() => user.teamName = team);
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ] else if (_section == 2) ...[
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: () => _openAddAreaDialog(context),
              icon: const Icon(Icons.add_location_alt_outlined),
              label: const Text('Add Area'),
            ),
          ),
          const SizedBox(height: 12),
          for (final area in MunicipalArea.areas)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text(
                  '${area.name} (${area.zoneCode})',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  'Traffic importance: ${area.trafficImportance}/5 (30% priority weight)',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Decrease traffic importance for ${area.name}',
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: area.trafficImportance > 1
                          ? () => setState(() => area.trafficImportance--)
                          : null,
                    ),
                    Text(
                      '${area.trafficImportance}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    IconButton(
                      tooltip: 'Increase traffic importance for ${area.name}',
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: area.trafficImportance < 5
                          ? () => setState(() => area.trafficImportance++)
                          : null,
                    ),
                  ],
                ),
              ),
            ),
        ] else ...[
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: () => _openAddTeamDialog(context),
              icon: const Icon(Icons.group_add_outlined),
              label: const Text('Add Repair Team'),
            ),
          ),
          const SizedBox(height: 12),
          for (final team in RepairTeamRecord.records)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: SwitchListTile(
                title: Text(
                  team.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(team.specialization),
                value: team.isActive,
                onChanged: (val) {
                  setState(() => team.isActive = val);
                  raastaStore.notifyDataChanged();
                },
              ),
            ),
        ],
      ],
    );
      },
    );
  }

  Future<void> _openInviteUserDialog(BuildContext context) async {
    final created = await showDialog<AdminUserAccount>(
      context: context,
      builder: (_) => const _InviteUserDialog(),
    );
    if (created != null && mounted) {
      setState(() => AdminUserAccount.users.insert(0, created));
    }
  }

  Future<void> _openAddAreaDialog(BuildContext context) async {
    final created = await showDialog<MunicipalArea>(
      context: context,
      builder: (_) => const _AddAreaDialog(),
    );
    if (created != null && mounted) {
      setState(() => MunicipalArea.areas.add(created));
    }
  }

  Future<void> _openAddTeamDialog(BuildContext context) async {
    final created = await showDialog<RepairTeamRecord>(
      context: context,
      builder: (_) => const _AddTeamDialog(),
    );
    if (created != null && mounted) {
      setState(() => RepairTeamRecord.records.add(created));
      raastaStore.notifyDataChanged();
    }
  }
}

class _InviteUserDialog extends StatefulWidget {
  const _InviteUserDialog();

  @override
  State<_InviteUserDialog> createState() => _InviteUserDialogState();
}

class _InviteUserDialogState extends State<_InviteUserDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  String _role = 'supervisor';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add / Invite Staff'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Full name'),
              validator: (v) =>
                  v == null || v.trim().length < 2 ? 'Enter a full name' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: const InputDecoration(labelText: 'Email'),
              validator: (v) {
                final text = v?.trim() ?? '';
                if (text.isEmpty || !text.contains('@')) {
                  return 'Enter a valid email address';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _role,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Role'),
              items: [
                for (final r in AdminUserAccount.availableRoles)
                  DropdownMenuItem(
                    value: r,
                    child: Text(AdminUserAccount.formatRole(r)),
                  ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _role = v);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              AdminUserAccount(
                id: 'usr-${AdminUserAccount.users.length + 1}',
                fullName: _nameCtrl.text.trim(),
                email: _emailCtrl.text.trim(),
                role: _role,
                teamName:
                    _role == 'crew' ? RepairTeamRecord.records.first.name : null,
              ),
            );
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}

class _AddAreaDialog extends StatefulWidget {
  const _AddAreaDialog();

  @override
  State<_AddAreaDialog> createState() => _AddAreaDialogState();
}

class _AddAreaDialogState extends State<_AddAreaDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  int _importance = 3;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add municipal area'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Area name'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter an area name' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _codeCtrl,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(labelText: 'Zone code'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter a zone code' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _importance,
              isExpanded: true,
              decoration:
                  const InputDecoration(labelText: 'Traffic importance (1-5)'),
              items: [
                for (var i = 1; i <= 5; i++)
                  DropdownMenuItem(value: i, child: Text('$i')),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _importance = v);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              MunicipalArea(
                name: _nameCtrl.text.trim(),
                zoneCode: _codeCtrl.text.trim().toUpperCase(),
                trafficImportance: _importance,
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _AddTeamDialog extends StatefulWidget {
  const _AddTeamDialog();

  @override
  State<_AddTeamDialog> createState() => _AddTeamDialogState();
}

class _AddTeamDialogState extends State<_AddTeamDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _specCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _specCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add repair team'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Team name'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter a team name' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _specCtrl,
              decoration: const InputDecoration(labelText: 'Specialization'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              RepairTeamRecord(
                name: _nameCtrl.text.trim(),
                specialization: _specCtrl.text.trim().isEmpty
                    ? 'General Road Repair'
                    : _specCtrl.text.trim(),
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _AdminReportCard extends StatelessWidget {
  const _AdminReportCard({required this.item});
  final RoadWorkItem item;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(
                    backgroundColor: AppTheme.lime,
                    foregroundColor: AppTheme.graphite,
                    child: Icon(Icons.warning_amber_outlined),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.issue,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${item.road} • ${item.area} • ${item.id}',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: AppTheme.mutedText(context)),
                        ),
                      ],
                    ),
                  ),
                  _SeverityBadge(item.severity),
                ],
              ),
              const SizedBox(height: 12),
              _DamagePhotoBanner(
                label: 'Reported damage photo',
                caption: '${item.category ?? 'Road damage'} • ${item.area}',
              ),
              const SizedBox(height: 12),
              Text(
                'Reported ${shortDate(item.reported)} • Safety risk ${item.safetyRisk}/5 • ${item.score.toStringAsFixed(1)} priority',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppTheme.mutedText(context)),
              ),
              const SizedBox(height: 14),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: () => _review(context),
                    child: const Text('Review details'),
                  ),
                  TextButton(
                    onPressed: () => _resolve(context, 'Duplicate'),
                    child: const Text('Duplicate'),
                  ),
                  TextButton(
                    onPressed: () => _resolve(context, 'Rejected'),
                    child: const Text('Reject'),
                  ),
                  FilledButton(
                    onPressed: () => _verify(context),
                    child: const Text('Verify report'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );

  void _review(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _AdminReviewPage(item: item),
      ),
    );
  }

  void _verify(BuildContext context) {
    final previous = item.status;
    item.status = 'Verified';
    raastaStore.notifyDataChanged();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item.id} verified and queued for dispatch.'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            item.status = previous;
            raastaStore.notifyDataChanged();
          },
        ),
      ),
    );
  }

  void _resolve(BuildContext context, String status) => showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Mark report as $status?'),
          content: Text(
            '${item.id} will be removed from the verification queue and marked as $status.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                item.status = status;
                Navigator.pop(ctx);
                raastaStore.notifyDataChanged();
              },
              child: Text('Mark $status'),
            ),
          ],
        ),
      );
}

class _AdminReviewPage extends StatefulWidget {
  const _AdminReviewPage({required this.item});
  final RoadWorkItem item;

  @override
  State<_AdminReviewPage> createState() => _AdminReviewPageState();
}

class _AdminReviewPageState extends State<_AdminReviewPage> {
  late String _severity = widget.item.severity;
  late int _risk = widget.item.safetyRisk;
  late final TextEditingController _remarksController =
      TextEditingController(text: widget.item.notes);

  @override
  void dispose() {
    _remarksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final hasCoords = item.latitude != null && item.longitude != null;
    final coords = hasCoords ? LatLng(item.latitude!, item.longitude!) : null;
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      appBar: AppBar(title: Text('Review ${item.id}')),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            width < 600 ? 16 : 36,
            20,
            width < 600 ? 16 : 36,
            32,
          ),
          children: [
            Text(
              item.issue,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(label: Text(item.category ?? 'Pothole')),
                Chip(label: Text('By ${item.reporterName ?? 'Citizen'}')),
                Chip(label: Text('${item.confirmations ?? 1} report(s)')),
                Chip(label: Text('Reported ${shortDate(item.reported)}')),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Damage photo',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            _DamagePhotoBox(photoPath: item.photoPath),
            const SizedBox(height: 16),
            Text(
              'Location',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              '${item.road} • ${item.area}'
              '${hasCoords ? ' (${item.latitude!.toStringAsFixed(4)}, ${item.longitude!.toStringAsFixed(4)})' : ''}',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppTheme.mutedText(context)),
            ),
            if (coords != null) ...[
              const SizedBox(height: 8),
              OsmPinPickerMap(
                selectedLocation: coords,
                focusCenter: coords,
                height: 200,
                readOnly: true,
              ),
            ],
            const SizedBox(height: 16),
            Text(
              'Description',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  item.description ??
                      'Reported road surface damage causing traffic slowdown and hazard for commuters.',
                ),
              ),
            ),
            const SizedBox(height: 18),
            DropdownButtonFormField<String>(
              initialValue: _severity,
              isExpanded: true,
              decoration:
                  const InputDecoration(labelText: 'Confirm severity'),
              items: ['Low', 'Medium', 'High', 'Critical']
                  .map((value) =>
                      DropdownMenuItem(value: value, child: Text(value)))
                  .toList(),
              onChanged: (value) =>
                  setState(() => _severity = value ?? _severity),
            ),
            const SizedBox(height: 14),
            Text(
              'Safety risk: $_risk / 5',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Slider(
              value: _risk.toDouble(),
              min: 1,
              max: 5,
              divisions: 4,
              label: '$_risk',
              onChanged: (value) => setState(() => _risk = value.round()),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _remarksController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Admin remarks (optional)',
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      item.severity = _severity;
                      item.safetyRisk = _risk;
                      item.score = (item.score * .8) + (_risk * 4);
                      item.notes = _remarksController.text.trim();
                      raastaStore.notifyDataChanged();
                      Navigator.pop(context);
                    },
                    child: const Text('Save review'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SupervisorWorkspace extends StatefulWidget {
  const _SupervisorWorkspace();

  @override
  State<_SupervisorWorkspace> createState() => _SupervisorWorkspaceState();
}

class _SupervisorWorkspaceState extends State<_SupervisorWorkspace> {
  int _tab = 0;
  bool _myAreasOnly = false;
  bool _delayedOnly = false;
  static const _myAreas = {'F-7', 'I-8'};

  bool _matchesScope(RoadWorkItem item) {
    if (_myAreasOnly && !_myAreas.contains(item.area)) return false;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: raastaStore,
      builder: (context, _) {
        final ready = raastaStore.workItems
            .where((i) => i.status == 'Verified' && _matchesScope(i))
            .toList()
          ..sort((a, b) => b.score.compareTo(a.score));

        final allAssigned = raastaStore.workItems
            .where((i) =>
                (i.status == 'Assigned' ||
                    i.status == 'In Progress' ||
                    i.status == 'Completed') &&
                _matchesScope(i))
            .toList();

        final assigned = _delayedOnly
            ? allAssigned.where((i) => i.delayed).toList()
            : allAssigned;
        final delayed = allAssigned.where((i) => i.delayed).toList();

        return _WorkspaceFrame(
      title: 'Team dispatch',
      subtitle:
          'Assign verified road repairs across your areas, reschedule delays, and balance crew workload.',
      children: [
        _StatsRow(values: [
          (
            label: 'Ready to assign',
            value: '${ready.length}',
            icon: Icons.playlist_add_check,
          ),
          (
            label: 'Active work',
            value:
                '${allAssigned.where((i) => i.status != 'Completed').length}',
            icon: Icons.groups_outlined,
          ),
          (
            label: 'Delayed',
            value: '${delayed.length}',
            icon: Icons.event_busy_outlined,
          ),
        ]),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('All Areas'),
              selected: !_myAreasOnly,
              onSelected: (_) => setState(() => _myAreasOnly = false),
            ),
            ChoiceChip(
              label: Text('My Areas (${_myAreas.join(', ')})'),
              selected: _myAreasOnly,
              onSelected: (_) => setState(() => _myAreasOnly = true),
            ),
            FilterChip(
              label: const Text('Delayed only'),
              selected: _delayedOnly,
              onSelected: (v) => setState(() => _delayedOnly = v),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SegmentedButton<int>(
          segments: const [
            ButtonSegment<int>(value: 0, label: Text('Queue')),
            ButtonSegment<int>(value: 1, label: Text('Assigned')),
            ButtonSegment<int>(value: 2, label: Text('Workload')),
          ],
          selected: {_tab},
          onSelectionChanged: (sel) => setState(() => _tab = sel.first),
        ),
        const SizedBox(height: 16),
        if (_tab == 0) ...[
          if (ready.isEmpty)
            const _EmptyMessage(
              icon: Icons.task_alt,
              text: 'No verified reports are waiting for a team.',
            )
          else
            for (final item in ready)
              _DispatchCard(
                item: item,
                onAssign: () => _assign(item),
              ),
        ] else if (_tab == 1) ...[
          if (assigned.isEmpty)
            const _EmptyMessage(
              icon: Icons.assignment_outlined,
              text: 'No matching repair assignments.',
            )
          else
            for (final item in assigned)
              Column(
                children: [
                  _AssignmentSummary(item: item),
                  if (item.status != 'Completed')
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: TextButton.icon(
                          onPressed: () => _assign(item),
                          icon: const Icon(Icons.swap_horiz, size: 18),
                          label: const Text('Reassign / Reschedule'),
                        ),
                      ),
                    ),
                ],
              ),
        ] else ...[
          for (final team in RepairTeamRecord.records)
            Builder(
              builder: (context) {
                final teamItems = raastaStore.workItems
                    .where((i) => i.team == team.name)
                    .toList();
                final activeCount = teamItems
                    .where((i) =>
                        i.status == 'Assigned' || i.status == 'In Progress')
                    .length;
                final delayedCount = teamItems.where((i) => i.delayed).length;
                final doneCount =
                    teamItems.where((i) => i.status == 'Completed').length;
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: team.isActive
                          ? AppTheme.lime
                          : AppTheme.surfaceSubtle(context),
                      foregroundColor: AppTheme.graphite,
                      child: const Icon(Icons.construction),
                    ),
                    title: Text(
                      team.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${team.specialization}\n'
                      'Active: $activeCount • Delayed: $delayedCount • Completed: $doneCount',
                    ),
                    isThreeLine: true,
                    trailing: Chip(
                      label: Text(team.isActive ? 'Active' : 'Inactive'),
                    ),
                  ),
                );
              },
            ),
        ],
      ],
    );
      },
    );
  }

  Future<void> _assign(RoadWorkItem item) async {
    final result = await showDialog<({String team, DateTime date})>(
      context: context,
      builder: (_) => _AssignDialog(
        initialTeam: item.team,
        initialDate: item.targetDate,
      ),
    );
    if (result != null) {
      item.team = result.team;
      item.targetDate = result.date;
      if (item.status == 'Verified') {
        item.status = 'Assigned';
      }
      raastaStore.notifyDataChanged();
    }
  }
}

class _DispatchCard extends StatelessWidget {
  const _DispatchCard({required this.item, required this.onAssign});
  final RoadWorkItem item;
  final VoidCallback onAssign;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.issue,
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  _SeverityBadge(item.severity),
                ],
              ),
              const SizedBox(height: 5),
              Text('${item.road} • ${item.area} • ${item.id}'),
              const SizedBox(height: 5),
              Text(
                'Priority ${item.score.toStringAsFixed(1)} • Safety risk ${item.safetyRisk}/5',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppTheme.mutedText(context)),
              ),
              const SizedBox(height: 10),
              _DamagePhotoBanner(
                label: 'Verified damage photo',
                caption: '${item.category ?? 'Road damage'} • ${item.road}',
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  onPressed: onAssign,
                  icon: const Icon(Icons.group_add_outlined),
                  label: const Text('Assign team'),
                ),
              ),
            ],
          ),
        ),
      );
}

class _AssignDialog extends StatefulWidget {
  const _AssignDialog({this.initialTeam, this.initialDate});
  final String? initialTeam;
  final DateTime? initialDate;

  @override
  State<_AssignDialog> createState() => _AssignDialogState();
}

class _AssignDialogState extends State<_AssignDialog> {
  late final List<String> _teams = RoadWorkItem.activeTeamNames;
  late String? _team = _teams.contains(widget.initialTeam)
      ? widget.initialTeam
      : null;
  late DateTime _date = widget.initialDate != null &&
          widget.initialDate!.isAfter(DateTime.now())
      ? widget.initialDate!
      : DateTime.now().add(const Duration(days: 5));

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Assign repair team'),
        content: _teams.isEmpty
            ? const Text(
                'No active repair teams are available. Activate a team in Admin settings first.',
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _team,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Repair team'),
                    items: _teams
                        .map((team) =>
                            DropdownMenuItem(value: team, child: Text(team)))
                        .toList(),
                    onChanged: (value) => setState(() => _team = value),
                  ),
                  const SizedBox(height: 14),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event_outlined),
                    title: const Text('Target date'),
                    subtitle: Text(shortDate(_date)),
                    trailing: const Icon(Icons.edit_calendar_outlined),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _date,
                        firstDate: DateTime.now(),
                        lastDate:
                            DateTime.now().add(const Duration(days: 180)),
                      );
                      if (picked != null) setState(() => _date = picked);
                    },
                  ),
                ],
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: _team == null
                ? null
                : () => Navigator.pop(context, (team: _team!, date: _date)),
            child: const Text('Assign'),
          ),
        ],
      );
}

class _AssignmentSummary extends StatelessWidget {
  const _AssignmentSummary({required this.item});
  final RoadWorkItem item;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 9),
        child: ListTile(
          leading: Icon(
            item.delayed ? Icons.warning_amber : Icons.handyman_outlined,
            color: item.delayed
                ? AppTheme.dangerColor(context)
                : (AppTheme.isDark(context)
                    ? AppTheme.stone
                    : AppTheme.graphite),
          ),
          title: Text(
            item.issue,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            '${item.team ?? 'No team'} • Due ${shortDate(item.targetDate)}${item.delayed ? ' • DELAYED' : ''}',
          ),
          trailing: _StatusPill(item.status),
        ),
      );
}

class _CrewWorkspace extends StatefulWidget {
  const _CrewWorkspace({this.lockedTeam});

  final String? lockedTeam;

  @override
  State<_CrewWorkspace> createState() => _CrewWorkspaceState();
}

class _CrewWorkspaceState extends State<_CrewWorkspace> {
  late String _activeTeam =
      widget.lockedTeam ?? RepairTeamRecord.records.first.name;

  @override
  void didUpdateWidget(covariant _CrewWorkspace oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.lockedTeam != null && widget.lockedTeam != _activeTeam) {
      _activeTeam = widget.lockedTeam!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: raastaStore,
      builder: (context, _) {
        final teamNames = RepairTeamRecord.records.map((t) => t.name).toList();
        if (widget.lockedTeam != null) {
          _activeTeam = widget.lockedTeam!;
        } else if (!teamNames.contains(_activeTeam) && teamNames.isNotEmpty) {
          _activeTeam = teamNames.first;
        }

        final openTasks = raastaStore.workItems
            .where((i) =>
                i.team == _activeTeam &&
                (i.status == 'Assigned' || i.status == 'In Progress'))
            .toList();
        final completedTasks = raastaStore.workItems
            .where((i) => i.team == _activeTeam && i.status == 'Completed')
            .toList();
        final active = openTasks.where((i) => i.status == 'In Progress').length;

        return _WorkspaceFrame(
      title: 'Repair team tasks',
      subtitle:
          'Scoped to $_activeTeam. Only assignments for this team are shown.',
      children: [
        Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                const Icon(Icons.groups_outlined, size: 20),
                const SizedBox(width: 10),
                const Text(
                  'Assigned team:',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: widget.lockedTeam != null
                      ? Text(
                          _activeTeam,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        )
                      : DropdownButton<String>(
                          isExpanded: true,
                          value: _activeTeam,
                          underline: const SizedBox.shrink(),
                          items: [
                            for (final team in RepairTeamRecord.records)
                              DropdownMenuItem(
                                value: team.name,
                                child: Text(team.name),
                              ),
                          ],
                          onChanged: (next) {
                            if (next != null) {
                              setState(() => _activeTeam = next);
                            }
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
        _StatsRow(values: [
          (
            label: 'Assigned',
            value:
                '${openTasks.where((i) => i.status == 'Assigned').length}',
            icon: Icons.assignment_outlined,
          ),
          (
            label: 'In progress',
            value: '$active',
            icon: Icons.construction_outlined,
          ),
          (
            label: 'Delayed',
            value: '${openTasks.where((i) => i.delayed).length}',
            icon: Icons.event_busy_outlined,
          ),
          (
            label: 'Completed',
            value: '${completedTasks.length}',
            icon: Icons.check_circle_outline,
          ),
        ]),
        const SizedBox(height: 20),
        for (final task in openTasks) _CrewTaskCard(item: task),
        if (openTasks.isEmpty)
          _EmptyMessage(
            icon: Icons.task_alt,
            text: 'No open tasks are assigned to $_activeTeam.',
          ),
        if (completedTasks.isNotEmpty) ...[
          const SizedBox(height: 22),
          Text(
            'Completed by $_activeTeam',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          for (final done in completedTasks) _AssignmentSummary(item: done),
        ],
      ],
    );
      },
    );
  }
}

class _CrewTaskCard extends StatelessWidget {
  const _CrewTaskCard({required this.item});
  final RoadWorkItem item;

  void _showSiteDetails(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _ReportDetailsPage(item: item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.issue,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  _StatusPill(item.status),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${item.road} • ${item.area} • ${item.id}',
                style: TextStyle(color: AppTheme.mutedText(context)),
              ),
              const SizedBox(height: 10),
              _DamagePhotoBanner(
                label: item.proofPhotoAttached
                    ? 'Damage & completion proof attached'
                    : 'Reported damage photo',
                caption: '${item.category ?? 'Road damage'} • ${item.area}',
                hasProof: item.proofPhotoAttached,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 15,
                runSpacing: 7,
                children: [
                  Text('Priority ${item.score.toStringAsFixed(1)}'),
                  Text('Target ${shortDate(item.targetDate)}'),
                  if (item.delayed)
                    Text(
                      'Past target date',
                      style: TextStyle(
                        color: AppTheme.dangerColor(context),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
              if (item.notes.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 9),
                  child: Text('Update: ${item.notes}'),
                ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _showSiteDetails(context),
                    icon: const Icon(Icons.map_outlined, size: 18),
                    label: const Text('Site & photo'),
                  ),
                  FilledButton.icon(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => _CrewUpdateDialog(item: item),
                    ),
                    icon: Icon(
                      item.status == 'Assigned' ? Icons.play_arrow : Icons.check,
                    ),
                    label: Text(
                      item.status == 'Assigned'
                          ? 'Start work'
                          : 'Mark complete',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
}

class _CrewUpdateDialog extends StatefulWidget {
  const _CrewUpdateDialog({required this.item});
  final RoadWorkItem item;

  @override
  State<_CrewUpdateDialog> createState() => _CrewUpdateDialogState();
}

class _CrewUpdateDialogState extends State<_CrewUpdateDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller =
      TextEditingController(text: widget.item.notes);
  late final TextEditingController _materialsController =
      TextEditingController(text: widget.item.materialsUsed);
  late final TextEditingController _crewLeadController =
      TextEditingController(text: widget.item.crewLead);
  late final TextEditingController _durationController =
      TextEditingController(text: widget.item.durationHours);
  late bool _proofAttached = widget.item.proofPhotoAttached;
  String? _proofError;

  @override
  void dispose() {
    _controller.dispose();
    _materialsController.dispose();
    _crewLeadController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final completing = widget.item.status == 'In Progress';
    return AlertDialog(
      title: Text(completing ? 'Complete repair' : 'Start repair'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _controller,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: completing
                      ? 'Repair summary & work done *'
                      : 'Work notes',
                  hintText: completing
                      ? 'Describe the repair completed on site'
                      : 'Add a short field update',
                ),
                validator: completing
                    ? (v) => (v == null || v.trim().length < 10)
                        ? 'Enter at least 10 characters of repair details'
                        : null
                    : null,
              ),
              if (completing) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _materialsController,
                  decoration: const InputDecoration(
                    labelText: 'Materials used *',
                    hintText: 'e.g. Hot-mix asphalt, bitumen tack coat',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Specify materials used'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _crewLeadController,
                  decoration: const InputDecoration(
                    labelText: 'Crew lead / inspector *',
                    hintText: 'e.g. Usman Ali',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Enter crew lead name'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _durationController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Time spent (hours) *',
                    hintText: 'e.g. 2.5',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Enter repair duration'
                      : null,
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: () => setState(() {
                    _proofAttached = !_proofAttached;
                    if (_proofAttached) _proofError = null;
                  }),
                  icon: Icon(
                    _proofAttached
                        ? Icons.check_circle_outline
                        : Icons.camera_alt_outlined,
                  ),
                  label: Text(
                    _proofAttached
                        ? 'After-repair proof photo attached (tap to remove)'
                        : 'Attach after-repair photo *',
                  ),
                ),
                if (_proofAttached) ...[
                  const SizedBox(height: 8),
                  const _DamagePhotoBanner(
                    label: 'After-repair proof photo',
                    caption: 'Ready to submit for completion',
                    hasProof: true,
                    height: 92,
                  ),
                ],
                if (_proofError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _proofError!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (completing) {
              final valid = _formKey.currentState?.validate() ?? false;
              if (!_proofAttached) {
                setState(() {
                  _proofError =
                      'An after-repair proof photo is required to mark complete.';
                });
              }
              if (!valid || !_proofAttached) return;
              widget.item.materialsUsed = _materialsController.text.trim();
              widget.item.crewLead = _crewLeadController.text.trim();
              widget.item.durationHours = _durationController.text.trim();
            }
            widget.item.status = completing ? 'Completed' : 'In Progress';
            widget.item.notes = _controller.text.trim();
            widget.item.proofPhotoAttached = _proofAttached;
            raastaStore.notifyDataChanged();
            Navigator.pop(context);
          },
          child: Text(completing ? 'Complete task' : 'Start task'),
        ),
      ],
    );
  }
}

class _DamagePhotoBanner extends StatelessWidget {
  const _DamagePhotoBanner({
    required this.label,
    required this.caption,
    this.hasProof = false,
    this.height = 112,
  });

  final String label;
  final String caption;
  final bool hasProof;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/branding/rdrps_hero.png',
              fit: BoxFit.cover,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.12),
                    Colors.black.withValues(alpha: 0.68),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 10,
              right: 10,
              bottom: 8,
              child: Row(
                children: [
                  Icon(
                    hasProof
                        ? Icons.verified_outlined
                        : Icons.photo_camera_outlined,
                    size: 16,
                    color: AppTheme.lime,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 11,
                          ),
                        ),
                      ],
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

class _PlannerWorkspace extends StatefulWidget {
  const _PlannerWorkspace();

  @override
  State<_PlannerWorkspace> createState() => _PlannerWorkspaceState();
}

class _PlannerWorkspaceState extends State<_PlannerWorkspace> {
  String _selectedArea = 'All';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: raastaStore,
      builder: (context, _) {
        final allItems = raastaStore.workItems;
        final allAreas = allItems.map((i) => i.area).toSet().toList()..sort();
        final scoped = _selectedArea == 'All'
            ? allItems
            : allItems.where((i) => i.area == _selectedArea).toList();

        final total = scoped.length;
        final open = scoped
            .where((i) =>
                i.status != 'Completed' &&
                i.status != 'Rejected' &&
                i.status != 'Duplicate')
            .length;
        final completed = scoped.where((i) => i.status == 'Completed').length;
        final delayed = scoped.where((i) => i.delayed).length;
        final completionRate =
            total == 0 ? 0 : ((completed / total) * 100).round();

        final severities = ['Critical', 'High', 'Medium', 'Low'];
        final hotspots = scoped
            .where((i) => i.status != 'Completed' && i.score >= 70)
            .toList()
          ..sort((a, b) => b.score.compareTo(a.score));
        final dark = AppTheme.isDark(context);

        return _WorkspaceFrame(
      title: 'Area maintenance',
      subtitle:
          'Read-only analytics: defect volume, severity mix, priority hotspots, and team capacity.',
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('All Areas'),
              selected: _selectedArea == 'All',
              onSelected: (_) => setState(() => _selectedArea = 'All'),
            ),
            for (final area in allAreas)
              ChoiceChip(
                label: Text(area),
                selected: _selectedArea == area,
                onSelected: (_) => setState(() => _selectedArea = area),
              ),
          ],
        ),
        const SizedBox(height: 16),
        _StatsRow(values: [
          (
            label: 'Total reports',
            value: '$total',
            icon: Icons.insert_chart_outlined,
          ),
          (label: 'Open', value: '$open', icon: Icons.pending_actions),
          (
            label: 'Completed ($completionRate%)',
            value: '$completed',
            icon: Icons.task_alt,
          ),
          (
            label: 'Delayed',
            value: '$delayed',
            icon: Icons.event_busy_outlined,
          ),
        ]),
        const SizedBox(height: 22),
        Text(
          'Live defect map',
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 360,
            child: OsmReportsOverviewMap(
              embedded: true,
              bottomOverlayInset: 12,
              reports: [
                for (final item in scoped)
                  CitizenReport(
                    id: item.id,
                    title: item.issue,
                    area: item.area,
                    road: item.road,
                    severity: item.severity,
                    status: item.status == 'Pending Review'
                        ? 'Submitted'
                        : item.status,
                    date: item.reported,
                    description: item.description ?? '',
                    category: item.category ?? 'Pothole',
                    latitude: item.latitude,
                    longitude: item.longitude,
                  ),
              ],
              onReportTap: (tapped) {
                final match =
                    scoped.where((i) => i.id == tapped.id).firstOrNull;
                if (match != null) {
                  _showReportDetails(context, match);
                }
              },
            ),
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'Severity distribution',
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final sev in severities)
                  Chip(
                    avatar: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: workSeverityColor(sev, dark: dark),
                        shape: BoxShape.circle,
                      ),
                    ),
                    label: Text(
                      '${scoped.where((i) => i.severity == sev).length} $sev',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'Reports by area',
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: allAreas.isEmpty
                ? const Text('No area data available.')
                : Column(
                    children: [
                      for (final area in allAreas)
                        _AreaBar(
                          area: area,
                          count:
                              allItems.where((i) => i.area == area).length,
                          max: allItems.length,
                          highlighted: _selectedArea == area,
                        ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'Priority hotspots',
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        if (hotspots.isEmpty)
          const _EmptyMessage(
            icon: Icons.check_circle_outline,
            text: 'No open high-priority hotspots in this selection.',
          )
        else
          for (final item in hotspots)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.location_on_outlined),
                title: Text(
                  '${item.area} • ${item.road}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text('${item.issue} • ${item.severity}'),
                trailing: _ScoreBadge(item.score),
                onTap: () => _showReportDetails(context, item),
              ),
            ),
        const SizedBox(height: 18),
        Text(
          'Team performance & capacity',
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        for (final team in RepairTeamRecord.records)
          Builder(
            builder: (context) {
              final teamItems =
                  scoped.where((i) => i.team == team.name).toList();
              final openCount =
                  teamItems.where((i) => i.status != 'Completed').length;
              final delayedCount = teamItems.where((i) => i.delayed).length;
              final doneCount =
                  teamItems.where((i) => i.status == 'Completed').length;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.groups_outlined),
                  title: Text(
                    team.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    'Open: $openCount • Delayed: $delayedCount • Completed: $doneCount',
                  ),
                  trailing: Chip(
                    label: Text(team.isActive ? 'Active' : 'Inactive'),
                  ),
                ),
              );
            },
          ),
      ],
    );
      },
    );
  }

  void _showReportDetails(BuildContext context, RoadWorkItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _ReportDetailsPage(item: item),
      ),
    );
  }
}

class _ReportDetailsPage extends StatelessWidget {
  const _ReportDetailsPage({required this.item});
  final RoadWorkItem item;

  @override
  Widget build(BuildContext context) {
    final hasCoords = item.latitude != null && item.longitude != null;
    final coords = hasCoords ? LatLng(item.latitude!, item.longitude!) : null;
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      appBar: AppBar(
        title: Text('${item.id} • Report details'),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          width < 600 ? 16 : 36,
          20,
          width < 600 ? 16 : 36,
          36,
        ),
        children: [
          Text(
            item.issue,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _StatusPill(item.status),
              _SeverityBadge(item.severity),
              Chip(label: Text(item.category ?? 'Pothole')),
              Chip(label: Text('Priority ${item.score.toStringAsFixed(1)}')),
              Chip(label: Text('Safety ${item.safetyRisk}/5')),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Reported ${shortDate(item.reported)} by ${item.reporterName ?? 'Citizen'} • ${item.confirmations ?? 1} report(s)',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppTheme.mutedText(context)),
          ),
          if (item.team != null) ...[
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: const Icon(Icons.construction_outlined),
                title: Text(
                  'Assigned to ${item.team}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text('Target date: ${shortDate(item.targetDate)}'),
                trailing: item.delayed
                    ? Chip(
                        label: Text(
                          'Delayed',
                          style: TextStyle(
                            color: AppTheme.dangerColor(context),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    : null,
              ),
            ),
          ],
          const SizedBox(height: 18),
          Text(
            'Damage photo',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          _DamagePhotoBox(photoPath: item.photoPath),
          const SizedBox(height: 20),
          Text(
            'Location',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            '${item.road} • ${item.area}'
            '${hasCoords ? ' (${item.latitude!.toStringAsFixed(4)}, ${item.longitude!.toStringAsFixed(4)})' : ''}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (coords != null) ...[
            const SizedBox(height: 10),
            OsmPinPickerMap(
              selectedLocation: coords,
              focusCenter: coords,
              height: 240,
              readOnly: true,
            ),
          ],
          const SizedBox(height: 20),
          Text(
            'Description',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                item.description ??
                    'Reported road surface damage causing traffic slowdown and hazard for commuters.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DamagePhotoBox extends StatelessWidget {
  const _DamagePhotoBox({required this.photoPath});
  final String? photoPath;

  @override
  Widget build(BuildContext context) {
    final path = photoPath;
    if (path == null || path.isEmpty || path == 'sample_preview') {
      return Container(
        height: 132,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppTheme.surfaceCard(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              path == 'sample_preview'
                  ? Icons.image_outlined
                  : Icons.no_photography_outlined,
              size: 30,
              color: AppTheme.mutedText(context),
            ),
            const SizedBox(height: 8),
            Text(
              path == 'sample_preview'
                  ? 'Sample preview photo attached'
                  : 'No damage photo attached',
              style: TextStyle(color: AppTheme.mutedText(context)),
            ),
          ],
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.network(
        path,
        height: 220,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          height: 120,
          color: AppTheme.surfaceSubtle(context),
          child: const Center(child: Text('Photo unavailable')),
        ),
      ),
    );
  }
}

class _AreaBar extends StatelessWidget {
  const _AreaBar({
    required this.area,
    required this.count,
    required this.max,
    this.highlighted = false,
  });
  final String area;
  final int count;
  final int max;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final barColor = highlighted
        ? AppTheme.lime
        : (dark ? AppTheme.stone : AppTheme.graphite);
    final value = max <= 0 ? 0.0 : (count / max).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          SizedBox(
            width: 78,
            child: Text(
              area,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 14,
                backgroundColor: AppTheme.surfaceSubtle(context),
                color: barColor,
              ),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 24,
            child: Text(
              '$count',
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _SeverityBadge extends StatelessWidget {
  const _SeverityBadge(this.severity);
  final String severity;

  @override
  Widget build(BuildContext context) {
    final color = workSeverityColor(severity, dark: AppTheme.isDark(context));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        severity,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill(this.status);
  final String status;

  @override
  Widget build(BuildContext context) {
    final color = workStatusColor(status, dark: AppTheme.isDark(context));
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

class _ScoreBadge extends StatelessWidget {
  const _ScoreBadge(this.score);
  final double score;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: AppTheme.lime,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          score.toStringAsFixed(1),
          style: const TextStyle(
            color: AppTheme.graphite,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
}

class _EmptyMessage extends StatelessWidget {
  const _EmptyMessage({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            Icon(icon, size: 34, color: AppTheme.mutedText(context)),
            const SizedBox(height: 9),
            Text(text, textAlign: TextAlign.center),
          ],
        ),
      );
}
