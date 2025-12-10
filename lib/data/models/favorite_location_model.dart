import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

part 'favorite_location_model.g.dart';

@HiveType(typeId: 0)
class FavoriteLocation {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String cityName;

  @HiveField(2)
  final String country;

  @HiveField(3)
  final double latitude;

  @HiveField(4)
  final double longitude;

  @HiveField(5)
  String label;

  @HiveField(6)
  String? customLabel;

  @HiveField(7)
  final DateTime addedAt;

  @HiveField(8)
  DateTime lastUpdated;

  @HiveField(9)
  bool isPinned;

  @HiveField(10)
  int? order;

  FavoriteLocation({
    required this.id,
    required this.cityName,
    required this.country,
    required this.latitude,
    required this.longitude,
    this.label = 'Custom',
    this.customLabel,
    required this.addedAt,
    required this.lastUpdated,
    this.isPinned = false,
    this.order,
  });

  // Create from weather data
  factory FavoriteLocation.fromWeather(
    String cityName,
    String country,
    double lat,
    double lon, {
    String label = 'Custom',
    String? customLabel,
  }) {
    return FavoriteLocation(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      cityName: cityName,
      country: country,
      latitude: lat,
      longitude: lon,
      label: label,
      customLabel: customLabel,
      addedAt: DateTime.now(),
      lastUpdated: DateTime.now(),
    );
  }

  // Create copy with updated fields
  FavoriteLocation copyWith({
    String? cityName,
    String? country,
    double? latitude,
    double? longitude,
    String? label,
    String? customLabel,
    DateTime? lastUpdated,
    bool? isPinned,
    int? order,
  }) {
    return FavoriteLocation(
      id: id,
      cityName: cityName ?? this.cityName,
      country: country ?? this.country,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      label: label ?? this.label,
      customLabel: customLabel ?? this.customLabel,
      addedAt: addedAt,
      lastUpdated: lastUpdated ?? DateTime.now(),
      isPinned: isPinned ?? this.isPinned,
      order: order ?? this.order,
    );
  }

  // Get display name
  String getDisplayName() {
    if (label == 'Custom' && customLabel != null && customLabel!.isNotEmpty) {
      return customLabel!;
    }
    return label;
  }

  // Get icon for label
  IconData getIcon() {
    switch (label) {
      case 'Home':
        return Icons.home;
      case 'Work':
        return Icons.work;
      case 'School':
        return Icons.school;
      case 'Gym':
        return Icons.fitness_center;
      case 'Custom':
        return Icons.location_on;
      default:
        return Icons.place;
    }
  }

  // To JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cityName': cityName,
      'country': country,
      'latitude': latitude,
      'longitude': longitude,
      'label': label,
      'customLabel': customLabel,
      'addedAt': addedAt.toIso8601String(),
      'lastUpdated': lastUpdated.toIso8601String(),
      'isPinned': isPinned,
      'order': order,
    };
  }

  // From JSON
  factory FavoriteLocation.fromJson(Map<String, dynamic> json) {
    return FavoriteLocation(
      id: json['id'],
      cityName: json['cityName'],
      country: json['country'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      label: json['label'] ?? 'Custom',
      customLabel: json['customLabel'],
      addedAt: DateTime.parse(json['addedAt']),
      lastUpdated: DateTime.parse(json['lastUpdated']),
      isPinned: json['isPinned'] ?? false,
      order: json['order'],
    );
  }
}
