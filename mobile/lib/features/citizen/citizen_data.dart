import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../app/theme.dart';

class CitizenReport {
  CitizenReport({
    required this.id,
    required this.title,
    required this.area,
    required this.road,
    required this.severity,
    required this.status,
    required this.date,
    required this.description,
    this.category = 'Pothole',
    this.latitude,
    this.longitude,
  });

  final String id;
  final String title;
  final String area;
  final String road;
  final String severity;
  String status;
  final DateTime date;
  final String description;
  final String category;
  final double? latitude;
  final double? longitude;

  /// Synchronized mirror of unified reports in [raastaStore].
  static List<CitizenReport> samples = [];
}

const islamabadAreas = <String, List<String>>{
  'F-6': ['Nazimuddin Road', 'Ataturk Avenue', 'School Road'],
  'F-7': ['Jinnah Super Market Road', 'College Road', 'F-7 Markaz Road'],
  'G-10': ['Khattak Road', 'Service Road North', 'G-10 Markaz Road'],
  'I-8': ['Service Road East', 'I-8 Markaz Road', 'Street 12'],
  'Blue Area': ['Jinnah Avenue', 'Faisal Avenue', 'Khayaban-e-Iqbal'],
};

const islamabadAreaCenters = <String, LatLng>{
  'F-6': LatLng(33.7294, 73.0752),
  'F-7': LatLng(33.7215, 73.0561),
  'G-10': LatLng(33.6798, 73.0185),
  'I-8': LatLng(33.6684, 73.0748),
  'Blue Area': LatLng(33.7077, 73.0501),
};

Color reportStatusColor(String status, {bool dark = false}) =>
    AppTheme.statusColor(status, dark: dark);
