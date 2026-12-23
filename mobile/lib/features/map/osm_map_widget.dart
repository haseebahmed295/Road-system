import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../app/theme.dart';
import '../citizen/citizen_data.dart';

/// OpenFreeMap Liberty style backed by OpenStreetMap vector data (no API key).
const String kOsmStyleUrl = 'https://tiles.openfreemap.org/styles/liberty';

/// Default camera center: Islamabad, Pakistan.
const LatLng kIslamabadCenter = LatLng(33.6844, 73.0479);

bool get _isWidgetTest =>
    WidgetsBinding.instance.runtimeType.toString().contains('Test');

/// Interactive or read-only MapLibre + OpenStreetMap pin map.
class OsmPinPickerMap extends StatefulWidget {
  const OsmPinPickerMap({
    super.key,
    required this.selectedLocation,
    required this.focusCenter,
    this.onLocationSelected,
    this.height = 240,
    this.readOnly = false,
  });

  final LatLng? selectedLocation;
  final LatLng focusCenter;
  final ValueChanged<LatLng>? onLocationSelected;
  final double height;
  final bool readOnly;

  @override
  State<OsmPinPickerMap> createState() => _OsmPinPickerMapState();
}

class _OsmPinPickerMapState extends State<OsmPinPickerMap> {
  MapLibreMapController? _controller;
  Circle? _pinCircle;
  bool _styleReady = false;

  @override
  void didUpdateWidget(covariant OsmPinPickerMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusCenter != oldWidget.focusCenter && _controller != null) {
      _controller!.animateCamera(
        CameraUpdate.newLatLngZoom(widget.focusCenter, 14.2),
      );
    }
    if (widget.selectedLocation != oldWidget.selectedLocation && _styleReady) {
      _syncPinCircle();
    }
  }

  Future<void> _syncPinCircle() async {
    final controller = _controller;
    if (controller == null || !_styleReady) return;
    final loc = widget.selectedLocation;
    if (loc == null) return;

    if (_pinCircle == null) {
      _pinCircle = await controller.addCircle(
        CircleOptions(
          geometry: loc,
          circleRadius: 10,
          circleColor: '#D0F04A',
          circleStrokeColor: '#1E201D',
          circleStrokeWidth: 3,
        ),
      );
    } else {
      await controller.updateCircle(
        _pinCircle!,
        CircleOptions(geometry: loc),
      );
    }
  }

  void _handleTap(Point<double> _, LatLng coords) {
    if (widget.readOnly) return;
    widget.onLocationSelected?.call(coords);
  }

  @override
  Widget build(BuildContext context) {
    if (_isWidgetTest) {
      return _TestMapPlaceholder(
        height: widget.height,
        label: widget.selectedLocation == null
            ? 'Map preview'
            : 'Pinned ${widget.selectedLocation!.latitude.toStringAsFixed(4)}, '
                '${widget.selectedLocation!.longitude.toStringAsFixed(4)}',
        onTap: widget.readOnly
            ? null
            : () => widget.onLocationSelected?.call(widget.focusCenter),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: widget.height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            MapLibreMap(
              initialCameraPosition: CameraPosition(
                target: widget.selectedLocation ?? widget.focusCenter,
                zoom: widget.selectedLocation != null ? 15.0 : 12.6,
              ),
              styleString: kOsmStyleUrl,
              myLocationEnabled: false,
              compassEnabled: true,
              attributionEnabled: false,
              gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                Factory<OneSequenceGestureRecognizer>(
                  () => EagerGestureRecognizer(),
                ),
              },
              onMapCreated: (controller) {
                _controller = controller;
              },
              onStyleLoadedCallback: () {
                _styleReady = true;
                _syncPinCircle();
              },
              onMapClick: widget.readOnly ? null : _handleTap,
            ),
            Positioned(
              top: 10,
              left: 10,
              child: _MapBadge(
                text: widget.selectedLocation == null
                    ? (widget.readOnly
                        ? 'Location coordinates unavailable'
                        : 'Tap map to drop pin')
                    : '${widget.selectedLocation!.latitude.toStringAsFixed(5)}, '
                        '${widget.selectedLocation!.longitude.toStringAsFixed(5)}',
              ),
            ),
            if (!widget.readOnly)
              Positioned(
                right: 10,
                bottom: 28,
                child: IconButton.filled(
                  tooltip: 'Center on selected area',
                  onPressed: () {
                    _controller?.animateCamera(
                      CameraUpdate.newLatLngZoom(widget.focusCenter, 14.5),
                    );
                    widget.onLocationSelected?.call(widget.focusCenter);
                  },
                  style: IconButton.styleFrom(
                    backgroundColor: AppTheme.lime,
                    foregroundColor: AppTheme.graphite,
                    minimumSize: const Size(48, 48),
                  ),
                  icon: const Icon(Icons.center_focus_strong),
                ),
              ),
            const Positioned(
              left: 8,
              bottom: 6,
              child: _OsmAttribution(),
            ),
          ],
        ),
      ),
    );
  }
}

enum _FilterMode { category, severity, status }

class _FilterChipDef {
  const _FilterChipDef({
    required this.value,
    required this.label,
    this.icon,
    this.color,
  });

  final String value;
  final String label;
  final IconData? icon;
  final Color? color;
}

const _categoryChips = <_FilterChipDef>[
  _FilterChipDef(value: 'All', label: 'All'),
  _FilterChipDef(
    value: 'Pothole',
    label: 'Pothole',
    icon: Icons.add_road,
    color: Color(0xFF9A4D16),
  ),
  _FilterChipDef(
    value: 'Crack',
    label: 'Crack',
    icon: Icons.broken_image_outlined,
    color: Color(0xFF6D4C41),
  ),
  _FilterChipDef(
    value: 'Broken Edge',
    label: 'Broken Edge',
    icon: Icons.warning_amber_rounded,
    color: Color(0xFFA61C1C),
  ),
  _FilterChipDef(
    value: 'Flooding',
    label: 'Flooding',
    icon: Icons.water_drop,
    color: Color(0xFF1F5480),
  ),
  _FilterChipDef(
    value: 'Signage',
    label: 'Signage',
    icon: Icons.traffic,
    color: Color(0xFF524680),
  ),
];

const _severityChips = <_FilterChipDef>[
  _FilterChipDef(value: 'All', label: 'All'),
  _FilterChipDef(
    value: 'Critical',
    label: 'Critical',
    icon: Icons.priority_high,
    color: AppTheme.severityCritical,
  ),
  _FilterChipDef(
    value: 'High',
    label: 'High',
    icon: Icons.arrow_upward,
    color: AppTheme.severityHigh,
  ),
  _FilterChipDef(
    value: 'Medium',
    label: 'Medium',
    icon: Icons.remove,
    color: AppTheme.severityMedium,
  ),
  _FilterChipDef(
    value: 'Low',
    label: 'Low',
    icon: Icons.arrow_downward,
    color: AppTheme.severityLow,
  ),
];

const _statusChips = <_FilterChipDef>[
  _FilterChipDef(value: 'All', label: 'All'),
  _FilterChipDef(
    value: 'Submitted',
    label: 'Submitted',
    icon: Icons.mark_email_unread_outlined,
    color: AppTheme.statusPendingReview,
  ),
  _FilterChipDef(
    value: 'Verified',
    label: 'Verified',
    icon: Icons.verified_outlined,
    color: AppTheme.statusVerified,
  ),
  _FilterChipDef(
    value: 'Assigned',
    label: 'Assigned',
    icon: Icons.assignment_ind_outlined,
    color: AppTheme.statusAssigned,
  ),
  _FilterChipDef(
    value: 'In Progress',
    label: 'In Progress',
    icon: Icons.construction,
    color: AppTheme.statusInProgress,
  ),
  _FilterChipDef(
    value: 'Completed',
    label: 'Completed',
    icon: Icons.check_circle_outline,
    color: AppTheme.statusCompleted,
  ),
];

/// Live OpenStreetMap overview with search, category/severity/status filters, and icon markers.
class OsmReportsOverviewMap extends StatefulWidget {
  const OsmReportsOverviewMap({
    super.key,
    required this.reports,
    required this.onReportTap,
    this.bottomOverlayInset,
    this.embedded = false,
  });

  final List<CitizenReport> reports;
  final ValueChanged<CitizenReport> onReportTap;

  /// Extra bottom padding for map overlays (e.g., to clear a floating nav bar).
  final double? bottomOverlayInset;

  /// True when placed inside a scrollable container like Planner analytics.
  final bool embedded;

  @override
  State<OsmReportsOverviewMap> createState() => _OsmReportsOverviewMapState();
}

class _OsmReportsOverviewMapState extends State<OsmReportsOverviewMap> {
  final TextEditingController _searchController = TextEditingController();
  final Map<String, CitizenReport> _symbolToReport = {};
  final Set<String> _registeredImages = {};

  MapLibreMapController? _controller;
  bool _styleReady = false;
  String _query = '';
  _FilterMode _mode = _FilterMode.category;
  String _selectedFilter = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant OsmReportsOverviewMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_styleReady && oldWidget.reports != widget.reports) {
      _renderMarkers();
    }
  }

  List<CitizenReport> get _filteredReports {
    final q = _query.trim().toLowerCase();
    return widget.reports.where((r) {
      if (r.latitude == null || r.longitude == null) return false;
      if (_selectedFilter != 'All') {
        final match = switch (_mode) {
          _FilterMode.category => r.category == _selectedFilter,
          _FilterMode.severity => r.severity == _selectedFilter,
          _FilterMode.status => r.status == _selectedFilter,
        };
        if (!match) return false;
      }
      if (q.isNotEmpty) {
        final hay =
            '${r.id} ${r.title} ${r.area} ${r.road} ${r.category} ${r.severity}'
                .toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedFilter = 'All';
    });
    _renderMarkers();
  }

  Future<void> _ensureMarkerImages(MapLibreMapController controller) async {
    for (final chip in _categoryChips) {
      if (chip.icon == null || chip.color == null) continue;
      final key = 'marker_${chip.value}';
      if (_registeredImages.contains(key)) continue;
      final bytes = await _buildMarkerPng(chip.icon!, chip.color!);
      await controller.addImage(key, bytes);
      _registeredImages.add(key);
    }
  }

  Future<Uint8List> _buildMarkerPng(IconData icon, Color fillColor) async {
    const size = 84.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(const Offset(size / 2, size / 2 + 2), 34, shadowPaint);

    final borderPaint = Paint()..color = Colors.white;
    canvas.drawCircle(const Offset(size / 2, size / 2), 35, borderPaint);

    final fillPaint = Paint()..color = fillColor;
    canvas.drawCircle(const Offset(size / 2, size / 2), 30, fillPaint);

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: 32,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: Colors.white,
        ),
      ),
    )..layout();

    textPainter.paint(
      canvas,
      Offset(
        (size - textPainter.width) / 2,
        (size - textPainter.height) / 2,
      ),
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(size.toInt(), size.toInt());
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  }

  Future<void> _renderMarkers() async {
    final controller = _controller;
    if (controller == null || !_styleReady) return;

    await _ensureMarkerImages(controller);
    await controller.clearSymbols();
    _symbolToReport.clear();

    for (final report in _filteredReports) {
      final iconKey = _registeredImages.contains('marker_${report.category}')
          ? 'marker_${report.category}'
          : 'marker_Pothole';

      final symbol = await controller.addSymbol(
        SymbolOptions(
          geometry: LatLng(report.latitude!, report.longitude!),
          iconImage: iconKey,
          iconSize: 0.56,
        ),
      );
      _symbolToReport[symbol.id] = report;
    }
  }

  void _onSearchSubmitted(String value) {
    final q = value.trim().toLowerCase();
    if (q.isEmpty) return;

    for (final entry in islamabadAreaCenters.entries) {
      if (entry.key.toLowerCase().contains(q)) {
        _controller?.animateCamera(
          CameraUpdate.newLatLngZoom(entry.value, 14.0),
        );
        return;
      }
    }

    final first = _filteredReports.firstOrNull;
    if (first != null && first.latitude != null && first.longitude != null) {
      _controller?.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(first.latitude!, first.longitude!),
          14.5,
        ),
      );
    }
  }

  List<_FilterChipDef> get _activeChips => switch (_mode) {
        _FilterMode.category => _categoryChips,
        _FilterMode.severity => _severityChips,
        _FilterMode.status => _statusChips,
      };

  @override
  Widget build(BuildContext context) {
    final visible = _filteredReports;
    final dark = AppTheme.isDark(context);
    final bottomInset = widget.bottomOverlayInset ??
        (widget.embedded
            ? 12.0
            : MediaQuery.paddingOf(context).bottom + 98.0);
    final chipSurface = dark ? AppTheme.darkSurface : Colors.white;
    final chipText = dark ? AppTheme.stone : AppTheme.graphite;
    final hasActiveFilter = _query.trim().isNotEmpty || _selectedFilter != 'All';

    if (_isWidgetTest) {
      return _TestMapPlaceholder(
        height: 360,
        label: 'Live OSM map (${visible.length} reports)',
        onTap: null,
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        MapLibreMap(
          initialCameraPosition: const CameraPosition(
            target: kIslamabadCenter,
            zoom: 12.2,
          ),
          styleString: kOsmStyleUrl,
          compassEnabled: true,
          attributionEnabled: false,
          gestureRecognizers: widget.embedded
              ? <Factory<OneSequenceGestureRecognizer>>{
                  Factory<OneSequenceGestureRecognizer>(
                    () => EagerGestureRecognizer(),
                  ),
                }
              : const <Factory<OneSequenceGestureRecognizer>>{},
          onMapCreated: (controller) {
            _controller = controller;
            controller.onSymbolTapped.add((symbol) {
              final report = _symbolToReport[symbol.id];
              if (report != null) widget.onReportTap(report);
            });
          },
          onStyleLoadedCallback: () {
            _styleReady = true;
            _renderMarkers();
          },
        ),
        Positioned(
          top: 10,
          left: 12,
          right: 12,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(28),
                color: chipSurface,
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() => _query = value);
                    _renderMarkers();
                  },
                  onSubmitted: _onSearchSubmitted,
                  decoration: InputDecoration(
                    hintText: 'Search Islamabad road, sector, or ID',
                    filled: false,
                    prefixIcon: const Icon(Icons.search, size: 22),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close, size: 20),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                              _renderMarkers();
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Material(
                elevation: 2,
                borderRadius: BorderRadius.circular(24),
                color: chipSurface,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ModePill(
                        label: 'Category',
                        selected: _mode == _FilterMode.category,
                        onTap: () {
                          setState(() {
                            _mode = _FilterMode.category;
                            _selectedFilter = 'All';
                          });
                          _renderMarkers();
                        },
                      ),
                      _ModePill(
                        label: 'Severity',
                        selected: _mode == _FilterMode.severity,
                        onTap: () {
                          setState(() {
                            _mode = _FilterMode.severity;
                            _selectedFilter = 'All';
                          });
                          _renderMarkers();
                        },
                      ),
                      _ModePill(
                        label: 'Status',
                        selected: _mode == _FilterMode.status,
                        onTap: () {
                          setState(() {
                            _mode = _FilterMode.status;
                            _selectedFilter = 'All';
                          });
                          _renderMarkers();
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _activeChips.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final chip = _activeChips[index];
                    final selected = _selectedFilter == chip.value;
                    return Material(
                      elevation: 2,
                      borderRadius: BorderRadius.circular(22),
                      color: selected
                          ? (dark ? AppTheme.lime : AppTheme.graphite)
                          : chipSurface,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(22),
                        onTap: () {
                          setState(() => _selectedFilter = chip.value);
                          _renderMarkers();
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (chip.icon != null) ...[
                                Icon(
                                  chip.icon,
                                  size: 16,
                                  color: selected
                                      ? (dark
                                          ? AppTheme.graphite
                                          : Colors.white)
                                      : (dark
                                          ? AppTheme.stone
                                          : (chip.color ?? AppTheme.graphite)),
                                ),
                                const SizedBox(width: 6),
                              ],
                              Text(
                                chip.label,
                                style: TextStyle(
                                  color: selected
                                      ? (dark
                                          ? AppTheme.graphite
                                          : Colors.white)
                                      : chipText,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        if (visible.isEmpty && hasActiveFilter)
          Positioned(
            left: 16,
            right: 16,
            bottom: bottomInset + 64,
            child: Card(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'No road issues match your current map filter.',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    TextButton(
                      onPressed: _resetFilters,
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Positioned(
          left: 12,
          bottom: bottomInset,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: chipSurface.withValues(alpha: .95),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .14),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Text(
                  '${visible.length} ${visible.length == 1 ? 'defect' : 'defects'} shown',
                  style: TextStyle(
                    color: chipText,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              const _OsmAttribution(),
            ],
          ),
        ),
        Positioned(
          right: 12,
          bottom: bottomInset,
          child: Material(
            elevation: 3,
            color: chipSurface,
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: 'Reset view to Islamabad',
              color: chipText,
              onPressed: () {
                _controller?.animateCamera(
                  CameraUpdate.newLatLngZoom(kIslamabadCenter, 12.2),
                );
              },
              icon: const Icon(Icons.center_focus_strong),
            ),
          ),
        ),
      ],
    );
  }
}

class _ModePill extends StatelessWidget {
  const _ModePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final selectedBg = dark ? AppTheme.lime : AppTheme.graphite;
    final selectedFg = dark ? AppTheme.graphite : Colors.white;
    final unselectedFg = AppTheme.mutedText(context);

    return Semantics(
      button: true,
      selected: selected,
      label: '$label filter mode',
      child: Material(
        color: selected ? selectedBg : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Text(
                label,
                style: TextStyle(
                  color: selected ? selectedFg : unselectedFg,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MapBadge extends StatelessWidget {
  const _MapBadge({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.graphite.withValues(alpha: .9),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.location_on, color: AppTheme.lime, size: 15),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _OsmAttribution extends StatelessWidget {
  const _OsmAttribution();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Text(
        '© OpenStreetMap contributors',
        style: TextStyle(fontSize: 10, color: AppTheme.graphite),
      ),
    );
  }
}

class _TestMapPlaceholder extends StatelessWidget {
  const _TestMapPlaceholder({
    required this.height,
    required this.label,
    required this.onTap,
  });

  final double height;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Material(
        color: AppTheme.surfaceSubtle(context),
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: height,
            child: Center(
              child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
            ),
          ),
        ),
      ),
    );
  }
}
