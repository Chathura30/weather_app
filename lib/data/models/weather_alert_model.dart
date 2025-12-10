import 'dart:ui';

import 'package:flutter/material.dart';

class WeatherAlertModel {
  final String senderName;
  final String event;
  final DateTime start;
  final DateTime end;
  final String description;
  final List<String> tags;
  final String severity;

  WeatherAlertModel({
    required this.senderName,
    required this.event,
    required this.start,
    required this.end,
    required this.description,
    required this.tags,
    required this.severity,
  });

  factory WeatherAlertModel.fromJson(Map<String, dynamic> json) {
    return WeatherAlertModel(
      senderName: json['sender_name'] ?? 'Weather Service',
      event: json['event'] ?? 'Weather Alert',
      start: DateTime.fromMillisecondsSinceEpoch(json['start'] * 1000),
      end: DateTime.fromMillisecondsSinceEpoch(json['end'] * 1000),
      description: json['description'] ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      severity: _parseSeverity(json['tags']),
    );
  }

  static String _parseSeverity(List<dynamic>? tags) {
    if (tags == null) return 'Minor';
    if (tags.contains('Extreme')) return 'Extreme';
    if (tags.contains('Severe')) return 'Severe';
    if (tags.contains('Moderate')) return 'Moderate';
    return 'Minor';
  }

  Color getSeverityColor() {
    switch (severity) {
      case 'Extreme':
        return const Color(0xFF9C27B0);
      case 'Severe':
        return const Color(0xFFF44336);
      case 'Moderate':
        return const Color(0xFFFF9800);
      default:
        return const Color(0xFFFDD835);
    }
  }

  IconData getSeverityIcon() {
    switch (severity) {
      case 'Extreme':
        return Icons.dangerous;
      case 'Severe':
        return Icons.warning;
      case 'Moderate':
        return Icons.info;
      default:
        return Icons.notifications;
    }
  }
}
