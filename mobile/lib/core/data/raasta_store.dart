import 'package:flutter/foundation.dart';

import '../../features/citizen/citizen_data.dart';
import '../../features/operations/operations_data.dart';
import '../network/rdrps_live_service.dart';

/// Shared application state unifying Citizen and Operations views, bookmarks,
/// and live report sync status.
class RaastaStore extends ChangeNotifier {
  RaastaStore() {
    _syncCitizenMirror();
  }

  final Set<String> _bookmarkedIds = <String>{};
  bool _isSyncing = false;
  String? _syncError;
  bool _isLiveConnected = false;

  bool get isSyncing => _isSyncing;
  String? get syncError => _syncError;
  bool get isLiveConnected => _isLiveConnected;

  List<RoadWorkItem> get workItems => RoadWorkItem.items;

  List<CitizenReport> get citizenReports => CitizenReport.samples;

  Set<String> get bookmarkedIds => Set.unmodifiable(_bookmarkedIds);

  bool isBookmarked(String reportId) => _bookmarkedIds.contains(reportId);

  List<CitizenReport> get bookmarkedReports => citizenReports
      .where((r) => _bookmarkedIds.contains(r.id))
      .toList(growable: false);

  void toggleBookmark(String reportId) {
    if (!_bookmarkedIds.add(reportId)) {
      _bookmarkedIds.remove(reportId);
    }
    notifyListeners();
  }

  CitizenReport? findCitizenReport(String id) {
    for (final r in CitizenReport.samples) {
      if (r.id == id) return r;
    }
    return null;
  }

  String nextReportId() {
    var maxNum = 153;
    final regex = RegExp(r'RDR-\d{4}-(\d+)');
    for (final item in RoadWorkItem.items) {
      final match = regex.firstMatch(item.id);
      if (match != null) {
        final parsed = int.tryParse(match.group(1) ?? '');
        if (parsed != null && parsed > maxNum) maxNum = parsed;
      }
    }
    final year = DateTime.now().year;
    return 'RDR-$year-${(maxNum + 1).toString().padLeft(4, '0')}';
  }

  CitizenReport submitCitizenReport({
    required String area,
    required String road,
    required String category,
    required String severity,
    required String description,
    required String reporterName,
    double? latitude,
    double? longitude,
    bool hasSamplePhoto = false,
  }) {
    final trimmed = description.trim();
    final firstLine = trimmed.split('\n').first.trim();
    final title =
        firstLine.length > 56 ? '${firstLine.substring(0, 53)}...' : firstLine;
    final id = nextReportId();
    final now = DateTime.now();

    final workItem = RoadWorkItem(
      id: id,
      road: road,
      area: area,
      issue: title.isEmpty ? '$category on $road' : title,
      severity: severity,
      score: _initialPriorityScore(area, severity),
      safetyRisk: _defaultSafetyRisk(severity),
      reported: now,
      category: category,
      reporterName: reporterName,
      description: trimmed,
      latitude: latitude,
      longitude: longitude,
      photoPath: hasSamplePhoto ? 'sample_preview' : null,
      status: 'Pending Review',
    );

    RoadWorkItem.items.insert(0, workItem);
    _syncCitizenMirror();
    notifyListeners();
    return CitizenReport.samples.first;
  }

  void notifyDataChanged() {
    _syncCitizenMirror();
    notifyListeners();
  }

  Future<void> syncLiveReports({String? accessToken}) async {
    if (_isSyncing) return;
    _isSyncing = true;
    _syncError = null;
    notifyListeners();

    try {
      final live = await RdrpsLiveService.fetchLiveReports(
        accessToken: accessToken,
      );
      if (live != null && live.isNotEmpty) {
        _isLiveConnected = true;
        RoadWorkItem.items
          ..clear()
          ..addAll(live.map(_workItemFromCitizen));
        _syncCitizenMirror();
      } else {
        _isLiveConnected = false;
      }
    } catch (_) {
      _isLiveConnected = false;
      _syncError = 'Could not refresh live reports. Showing local records.';
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  void _syncCitizenMirror() {
    CitizenReport.samples = RoadWorkItem.items.map(_citizenFromWork).toList();
  }

  static CitizenReport _citizenFromWork(RoadWorkItem item) {
    final center = islamabadAreaCenters[item.area];
    return CitizenReport(
      id: item.id,
      title: item.issue,
      area: item.area,
      road: item.road,
      severity: item.severity,
      status: _citizenStatus(item.status),
      date: item.reported,
      description: item.description ??
          'Reported road surface damage causing traffic slowdown and hazard for commuters.',
      category: item.category ?? 'Pothole',
      latitude: item.latitude ?? center?.latitude,
      longitude: item.longitude ?? center?.longitude,
    );
  }

  static RoadWorkItem _workItemFromCitizen(CitizenReport report) {
    return RoadWorkItem(
      id: report.id,
      road: report.road,
      area: report.area,
      issue: report.title,
      severity: report.severity,
      score: _initialPriorityScore(report.area, report.severity),
      safetyRisk: _defaultSafetyRisk(report.severity),
      reported: report.date,
      category: report.category,
      reporterName: 'Citizen Reporter',
      description: report.description,
      latitude: report.latitude,
      longitude: report.longitude,
      photoPath: null,
      status: _workStatus(report.status),
    );
  }

  static String _citizenStatus(String workStatus) => switch (workStatus) {
        'Pending Review' => 'Submitted',
        'Verified' => 'Verified',
        'Assigned' => 'Assigned',
        'In Progress' => 'In Progress',
        'Completed' => 'Completed',
        'Rejected' || 'Duplicate' => 'Rejected',
        _ => 'Submitted',
      };

  static String _workStatus(String citizenStatus) => switch (citizenStatus) {
        'Submitted' => 'Pending Review',
        'Verified' => 'Verified',
        'Assigned' => 'Assigned',
        'In Progress' => 'In Progress',
        'Completed' => 'Completed',
        'Rejected' => 'Rejected',
        _ => 'Pending Review',
      };

  static int _defaultSafetyRisk(String severity) =>
      switch (severity.toLowerCase()) {
        'critical' => 5,
        'high' => 4,
        'medium' => 3,
        _ => 2,
      };

  static double _initialPriorityScore(String area, String severity) {
    final sevBase = switch (severity.toLowerCase()) {
      'critical' => 70.0,
      'high' => 55.0,
      'medium' => 38.0,
      _ => 22.0,
    };
    final areaWeight = MunicipalArea.areas
            .where((a) => a.name == area)
            .firstOrNull
            ?.trafficImportance ??
        3;
    return (sevBase + areaWeight * 4.5).clamp(10.0, 99.0);
  }
}

final RaastaStore raastaStore = RaastaStore();
