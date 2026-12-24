import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../app/theme.dart';
import '../../core/data/raasta_store.dart';
import '../auth/auth_service.dart';
import '../map/osm_map_widget.dart';
import 'citizen_data.dart';

class ReportWizardScreen extends StatefulWidget {
  const ReportWizardScreen({super.key, this.session});

  final AuthSession? session;

  @override
  State<ReportWizardScreen> createState() => _ReportWizardScreenState();
}

class _ReportWizardScreenState extends State<ReportWizardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _description = TextEditingController();
  int _step = 0;
  String? _area;
  String? _road;
  String _category = 'Pothole';
  String _severity = 'Medium';
  bool _photoAdded = false;
  LatLng? _selectedLatLng;
  String? _pinError;
  String? _photoError;

  LatLng get _focusCenter => _area != null
      ? (islamabadAreaCenters[_area] ?? kIslamabadCenter)
      : kIslamabadCenter;

  bool get _hasUnsavedChanges =>
      _area != null ||
      _road != null ||
      _selectedLatLng != null ||
      _description.text.trim().isNotEmpty ||
      _photoAdded;

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _confirmExit() async {
    if (!_hasUnsavedChanges) {
      Navigator.of(context).pop();
      return;
    }
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard report?'),
        content: const Text(
          'Your location, description, and selected options will be lost.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return PopScope(
      canPop: !_hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Report road damage'),
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back),
            onPressed: _confirmExit,
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              _WizardHeader(
                step: _step,
                onSelectStep: (target) {
                  if (target < _step) {
                    setState(() => _step = target);
                  }
                },
              ),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      compact ? 20 : 36,
                      16,
                      compact ? 20 : 36,
                      24,
                    ),
                    children: [
                      Text(
                        _stepTitles[_step],
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _stepDescriptions[_step],
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: AppTheme.mutedText(context)),
                      ),
                      const SizedBox(height: 20),
                      if (_step == 0) _locationStep(context),
                      if (_step == 1) _detailsStep(context),
                      if (_step == 2) _reviewStep(context),
                    ],
                  ),
                ),
              ),
              _WizardActions(
                onBack: _step == 0 ? null : _back,
                onNext: _step == 2 ? _submit : _next,
                label: _step == 2 ? 'Submit report' : 'Continue',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _locationStep(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButtonFormField<String>(
            initialValue: _area,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Area / sector',
              prefixIcon: Icon(Icons.location_city_outlined),
            ),
            items: islamabadAreas.keys
                .map((area) => DropdownMenuItem(value: area, child: Text(area)))
                .toList(),
            validator: (value) => value == null ? 'Choose the area' : null,
            onChanged: (value) => setState(() {
              _area = value;
              _road = null;
            }),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _road,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Road or street',
              prefixIcon: Icon(Icons.add_road),
            ),
            items: (_area == null ? const <String>[] : islamabadAreas[_area]!)
                .map((road) => DropdownMenuItem(value: road, child: Text(road)))
                .toList(),
            validator: (value) => value == null ? 'Choose the road' : null,
            onChanged:
                _area == null ? null : (value) => setState(() => _road = value),
          ),
          const SizedBox(height: 19),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Pin the location',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              TextButton.icon(
                onPressed: () => setState(() {
                  _selectedLatLng = _focusCenter;
                  _pinError = null;
                }),
                icon: const Icon(Icons.center_focus_strong, size: 18),
                label: const Text('Use area center'),
              ),
            ],
          ),
          OsmPinPickerMap(
            selectedLocation: _selectedLatLng,
            focusCenter: _focusCenter,
            onLocationSelected: (coords) => setState(() {
              _selectedLatLng = coords;
              _pinError = null;
            }),
          ),
          const SizedBox(height: 8),
          if (_pinError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                _pinError!,
                style: TextStyle(
                  color: AppTheme.dangerColor(context),
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          Text(
            _selectedLatLng != null
                ? 'Pinned at ${_selectedLatLng!.latitude.toStringAsFixed(5)}, ${_selectedLatLng!.longitude.toStringAsFixed(5)}. Tap map to adjust.'
                : 'Tap anywhere on the OpenStreetMap view to place a location pin.',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: AppTheme.mutedText(context)),
          ),
        ],
      );

  Widget _detailsStep(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _description,
            maxLines: 4,
            maxLength: 300,
            decoration: const InputDecoration(
              labelText: 'What is the road issue?',
              hintText: 'Describe the damage and nearby landmarks',
              alignLabelWithHint: true,
            ),
            validator: (value) => (value == null || value.trim().length < 10)
                ? 'Add a short description (at least 10 characters)'
                : null,
          ),
          const SizedBox(height: 17),
          Text(
            'Category',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final cat in [
                'Pothole',
                'Crack',
                'Broken Edge',
                'Flooding',
                'Signage',
              ])
                ChoiceChip(
                  label: Text(cat),
                  selected: _category == cat,
                  onSelected: (_) => setState(() => _category = cat),
                ),
            ],
          ),
          const SizedBox(height: 17),
          Text(
            'How serious is it?',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final level in ['Low', 'Medium', 'High', 'Critical'])
                ChoiceChip(
                  label: Text(level),
                  selected: _severity == level,
                  onSelected: (_) => setState(() => _severity = level),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Choose the level that best describes the visible road damage.',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: AppTheme.mutedText(context)),
          ),
          const SizedBox(height: 20),
          Text(
            'Add a photo',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          _PhotoPicker(
            isAdded: _photoAdded,
            onCamera: () => _choosePhoto('Camera'),
            onGallery: () => _choosePhoto('Gallery'),
          ),
          if (_photoError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _photoError!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      );

  Widget _reviewStep(BuildContext context) {
    final coordLabel = _selectedLatLng == null
        ? 'Not pinned'
        : '${_selectedLatLng!.latitude.toStringAsFixed(5)}, ${_selectedLatLng!.longitude.toStringAsFixed(5)}';
    final isDemo =
        (widget.session ?? AuthService.currentSession)?.isDemo ?? true;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Column(
            children: [
              _ReviewRow(
                icon: Icons.location_on_outlined,
                label: 'Location',
                value:
                    '${_area ?? 'Not selected'} • ${_road ?? 'Not selected'}',
              ),
              const Divider(height: 1),
              _ReviewRow(
                icon: Icons.pin_drop_outlined,
                label: 'Coordinates',
                value: coordLabel,
              ),
              const Divider(height: 1),
              _ReviewRow(
                icon: Icons.category_outlined,
                label: 'Category',
                value: _category,
              ),
              const Divider(height: 1),
              _ReviewRow(
                icon: Icons.warning_amber_outlined,
                label: 'Severity',
                value: _severity,
              ),
              const Divider(height: 1),
              _ReviewRow(
                icon: Icons.photo_outlined,
                label: 'Photo',
                value: _photoAdded
                    ? 'Sample photo attached'
                    : 'No photo attached',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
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
                Text(_description.text.trim()),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          isDemo
              ? 'Demo Mode: submitting saves this report locally and adds it to the map and verification queue.'
              : 'Submitting saves this report to the local queue and pins it on the Islamabad map.',
          style: TextStyle(color: AppTheme.mutedText(context)),
        ),
      ],
    );
  }

  void _next() {
    final formValid = _formKey.currentState?.validate() ?? false;
    if (_step == 0) {
      if (_selectedLatLng == null) {
        setState(() {
          _pinError = 'Tap the map or use area center to place a location pin.';
        });
      }
      if (!formValid || _selectedLatLng == null) return;
    } else if (_step == 1) {
      if (!_photoAdded) {
        setState(() {
          _photoError =
              'At least one road damage photo is required to submit a report.';
        });
      }
      if (!formValid || !_photoAdded) return;
    } else if (!formValid) {
      return;
    }

    if (_step < 2) {
      FocusScope.of(context).unfocus();
      setState(() => _step++);
    }
  }

  void _back() => setState(() => _step--);

  void _choosePhoto(String source) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add a photo',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                '$source upload uses a local sample attachment in this build.',
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() {
                    _photoAdded = true;
                    _photoError = null;
                  });
                },
                icon: Icon(
                  source == 'Camera'
                      ? Icons.camera_alt_outlined
                      : Icons.photo_library_outlined,
                ),
                label: const Text('Attach sample photo'),
              ),
              if (_photoAdded) ...[
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() => _photoAdded = false);
                  },
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Remove attached photo'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (!_photoAdded) {
      setState(() {
        _step = 1;
        _photoError =
            'At least one road damage photo is required to submit a report.';
      });
      return;
    }
    final session = widget.session ?? AuthService.currentSession;
    final report = raastaStore.submitCitizenReport(
      area: _area!,
      road: _road!,
      category: _category,
      severity: _severity,
      description: _description.text,
      reporterName: session?.fullName ?? 'Demo Citizen',
      latitude: _selectedLatLng?.latitude,
      longitude: _selectedLatLng?.longitude,
      hasSamplePhoto: _photoAdded,
    );
    Navigator.of(context).pop(report);
  }
}

const _stepTitles = [
  'Where is the damage?',
  'Tell us what happened',
  'Check your report',
];
const _stepLabels = ['1. Location', '2. Details', '3. Review'];
const _stepDescriptions = [
  'Choose the Islamabad area and mark the approximate road location.',
  'Add a few details so the road team understands the issue.',
  'Review the information before saving your report.',
];

class _WizardHeader extends StatelessWidget {
  const _WizardHeader({required this.step, required this.onSelectStep});
  final int step;
  final ValueChanged<int> onSelectStep;

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final activeColor = dark ? AppTheme.lime : AppTheme.graphite;
    final inactiveColor =
        (dark ? AppTheme.stone : AppTheme.graphite).withValues(alpha: .16);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Row(
        children: [
          for (var i = 0; i < 3; i++)
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i == 2 ? 0 : 8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: i < step ? () => onSelectStep(i) : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 5,
                          decoration: BoxDecoration(
                            color: i <= step ? activeColor : inactiveColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _stepLabels[i],
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: i <= step
                                        ? (dark
                                            ? AppTheme.stone
                                            : AppTheme.graphite)
                                        : AppTheme.mutedText(context),
                                    fontWeight: i == step
                                        ? FontWeight.w800
                                        : FontWeight.w500,
                                  ),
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

class _WizardActions extends StatelessWidget {
  const _WizardActions({
    required this.onBack,
    required this.onNext,
    required this.label,
  });
  final VoidCallback? onBack;
  final VoidCallback onNext;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          border: Border(
            top: BorderSide(color: Theme.of(context).dividerColor),
          ),
        ),
        child: Row(
          children: [
            if (onBack != null)
              OutlinedButton(onPressed: onBack, child: const Text('Back')),
            const Spacer(),
            FilledButton.icon(
              onPressed: onNext,
              icon: Icon(
                label == 'Submit report' ? Icons.check : Icons.arrow_forward,
              ),
              label: Text(label),
            ),
          ],
        ),
      );
}

class _PhotoPicker extends StatelessWidget {
  const _PhotoPicker({
    required this.isAdded,
    required this.onCamera,
    required this.onGallery,
  });
  final bool isAdded;
  final VoidCallback onCamera;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: AppTheme.surfaceCard(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: isAdded
            ? Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: AppTheme.lime.withValues(alpha: .45),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.image_outlined,
                      color: AppTheme.graphite,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'road_damage_sample.jpg',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          'Sample photo attached',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.mutedText(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Change photo',
                    onPressed: onGallery,
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ],
              )
            : Column(
                children: [
                  const Icon(Icons.add_photo_alternate_outlined, size: 34),
                  const SizedBox(height: 7),
                  const Text('A clear photo helps the repair team'),
                  const SizedBox(height: 13),
                  Wrap(
                    spacing: 9,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: onCamera,
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: const Text('Camera'),
                      ),
                      OutlinedButton.icon(
                        onPressed: onGallery,
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Gallery'),
                      ),
                    ],
                  ),
                ],
              ),
      );
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            Icon(icon),
            const SizedBox(width: 12),
            SizedBox(
              width: 88,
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
