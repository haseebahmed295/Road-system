import 'package:flutter/material.dart';

import '../../app/theme.dart';

class RoadWorkItem {
  RoadWorkItem({
    required this.id,
    required this.road,
    required this.area,
    required this.issue,
    required this.severity,
    required this.score,
    required this.safetyRisk,
    required this.reported,
    this.category = 'Pothole',
    this.reporterName = 'Zainab Ali',
    this.description =
        'Reported road surface damage causing traffic slowdown and hazard for commuters.',
    this.latitude,
    this.longitude,
    this.photoPath = 'reported_damage_photo',
    this.proofPhotoAttached = false,
    this.materialsUsed = '',
    this.crewLead = '',
    this.durationHours = '',
    this.confirmations = 1,
    this.status = 'Pending Review',
    this.team,
    this.targetDate,
    this.notes = '',
  });

  final String id;
  final String road;
  final String area;
  final String issue;
  final String? category;
  final String? reporterName;
  final String? description;
  final double? latitude;
  final double? longitude;
  final String? photoPath;
  bool proofPhotoAttached;
  String materialsUsed;
  String crewLead;
  String durationHours;
  final int? confirmations;
  String severity;
  double score;
  int safetyRisk;
  final DateTime reported;
  String status;
  String? team;
  DateTime? targetDate;
  String notes;

  bool get delayed =>
      targetDate != null &&
      targetDate!.isBefore(DateTime.now()) &&
      status != 'Completed';

  static final List<RoadWorkItem> items = [
    RoadWorkItem(
      id: 'RDR-2026-0152',
      road: 'Jinnah Super Market Road',
      area: 'F-7',
      issue: 'Deep pothole near bus stop',
      severity: 'Critical',
      score: 92.5,
      safetyRisk: 5,
      reported: DateTime(2026, 12, 7),
      category: 'Pothole',
      description:
          'A deep pothole in the left lane is causing vehicles to swerve near the bus stop.',
      latitude: 33.7215,
      longitude: 73.0561,
    ),
    RoadWorkItem(
      id: 'RDR-2026-0149',
      road: 'Khattak Road',
      area: 'G-10',
      issue: 'Cracked road surface',
      severity: 'High',
      score: 78.2,
      safetyRisk: 4,
      reported: DateTime(2026, 12, 6),
      category: 'Crack',
      description: 'Long cracks are spreading across one lane of the road.',
      latitude: 33.6798,
      longitude: 73.0185,
    ),
    RoadWorkItem(
      id: 'RDR-2026-0146',
      road: 'Service Road East',
      area: 'I-8',
      issue: 'Damaged manhole cover',
      severity: 'High',
      score: 73.8,
      safetyRisk: 5,
      reported: DateTime(2026, 12, 5),
      category: 'Broken Edge',
      description: 'The cover is broken and sits below the road surface.',
      latitude: 33.6684,
      longitude: 73.0748,
      status: 'Verified',
    ),
    RoadWorkItem(
      id: 'RDR-2026-0142',
      road: 'College Road',
      area: 'F-7',
      issue: 'Surface wear and loose gravel',
      severity: 'Medium',
      score: 52.4,
      safetyRisk: 2,
      reported: DateTime(2026, 12, 1),
      category: 'Broken Edge',
      description: 'Road edge crumbling beside the service lane turn.',
      latitude: 33.7235,
      longitude: 73.0598,
      status: 'Assigned',
      team: 'Alpha Road Crew',
      targetDate: DateTime(2026, 12, 12),
    ),
    RoadWorkItem(
      id: 'RDR-2026-0138',
      road: 'Jinnah Avenue',
      area: 'Blue Area',
      issue: 'Standing rainwater blocking lane',
      severity: 'High',
      score: 72.1,
      safetyRisk: 3,
      reported: DateTime(2026, 11, 29),
      category: 'Flooding',
      description: 'Clogged storm drain causing water pooling along the curb.',
      latitude: 33.7077,
      longitude: 73.0501,
      status: 'In Progress',
      team: 'Beta Asphalt Team',
      targetDate: DateTime(2026, 12, 5),
    ),
    RoadWorkItem(
      id: 'RDR-2026-0131',
      road: 'Street 12',
      area: 'I-8',
      issue: 'Pothole at intersection',
      severity: 'Medium',
      score: 48.6,
      safetyRisk: 3,
      reported: DateTime(2026, 11, 24),
      category: 'Pothole',
      description: 'Surface patched and compacted across the intersection.',
      latitude: 33.6712,
      longitude: 73.0785,
      status: 'Completed',
      team: 'Alpha Road Crew',
      targetDate: DateTime(2026, 12, 2),
    ),
    RoadWorkItem(
      id: 'RDR-2026-0127',
      road: 'Ataturk Avenue',
      area: 'F-6',
      issue: 'Faded pedestrian crossing sign',
      severity: 'Low',
      score: 31.2,
      safetyRisk: 1,
      reported: DateTime(2026, 11, 21),
      category: 'Signage',
      description: 'School zone warning sign is bent and barely visible.',
      latitude: 33.7294,
      longitude: 73.0752,
      status: 'Verified',
    ),
  ];

  static List<String> get activeTeamNames => RepairTeamRecord.records
      .where((t) => t.isActive)
      .map((t) => t.name)
      .toList();
}

class AdminUserAccount {
  AdminUserAccount({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.teamName,
  });

  final String id;
  final String fullName;
  final String email;
  String role;
  String? teamName;

  static const availableRoles = [
    'citizen',
    'admin',
    'supervisor',
    'crew',
    'planner',
  ];

  static String formatRole(String role) => switch (role) {
        'citizen' => 'Citizen',
        'admin' => 'Admin',
        'supervisor' => 'Supervisor',
        'crew' => 'Repair Team',
        'planner' => 'Planner',
        _ => role,
      };

  static final List<AdminUserAccount> users = [
    AdminUserAccount(
      id: 'usr-001',
      fullName: 'Ayesha Siddiqui',
      email: 'admin@rdrps.pk',
      role: 'admin',
    ),
    AdminUserAccount(
      id: 'usr-002',
      fullName: 'Bilal Mahmood',
      email: 'supervisor@rdrps.pk',
      role: 'supervisor',
    ),
    AdminUserAccount(
      id: 'usr-003',
      fullName: 'Usman Tariq',
      email: 'crew.alpha@rdrps.pk',
      role: 'crew',
      teamName: 'Alpha Road Crew',
    ),
    AdminUserAccount(
      id: 'usr-004',
      fullName: 'Hina Farooq',
      email: 'planner@rdrps.pk',
      role: 'planner',
    ),
    AdminUserAccount(
      id: 'usr-005',
      fullName: 'Zainab Ali',
      email: 'citizen@rdrps.pk',
      role: 'citizen',
    ),
  ];
}

class MunicipalArea {
  MunicipalArea({
    required this.name,
    required this.zoneCode,
    required this.trafficImportance,
  });

  final String name;
  final String zoneCode;
  int trafficImportance;

  static final List<MunicipalArea> areas = [
    MunicipalArea(name: 'Blue Area', zoneCode: 'ISB-BA', trafficImportance: 5),
    MunicipalArea(name: 'F-7', zoneCode: 'ISB-F7', trafficImportance: 4),
    MunicipalArea(name: 'G-10', zoneCode: 'ISB-G10', trafficImportance: 4),
    MunicipalArea(name: 'I-8', zoneCode: 'ISB-I8', trafficImportance: 3),
    MunicipalArea(name: 'F-6', zoneCode: 'ISB-F6', trafficImportance: 3),
  ];
}

class RepairTeamRecord {
  RepairTeamRecord({
    required this.name,
    required this.specialization,
    this.isActive = true,
  });

  final String name;
  final String specialization;
  bool isActive;

  static final List<RepairTeamRecord> records = [
    RepairTeamRecord(
      name: 'Alpha Road Crew',
      specialization: 'Potholes & Asphalt Patching',
    ),
    RepairTeamRecord(
      name: 'Beta Asphalt Team',
      specialization: 'Major Arterial Resurfacing',
    ),
    RepairTeamRecord(
      name: 'Gamma Maintenance',
      specialization: 'Drainage, Manholes & Signage',
    ),
  ];
}

Color workStatusColor(String status, {bool dark = false}) =>
    AppTheme.statusColor(status, dark: dark);

Color workSeverityColor(String severity, {bool dark = false}) =>
    AppTheme.severityColor(severity, dark: dark);

String shortDate(DateTime? date) {
  if (date == null) return 'Not set';
  return '${date.day.toString().padLeft(2, '0')} ${const [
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
    'Dec'
  ][date.month - 1]}';
}
