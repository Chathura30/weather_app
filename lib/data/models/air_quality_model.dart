class AirQualityModel {
  final int aqi;
  final double co;
  final double no2;
  final double o3;
  final double so2;
  final double pm2_5;
  final double pm10;
  final DateTime dateTime;

  AirQualityModel({
    required this.aqi,
    required this.co,
    required this.no2,
    required this.o3,
    required this.so2,
    required this.pm2_5,
    required this.pm10,
    required this.dateTime,
  });

  factory AirQualityModel.fromJson(Map<String, dynamic> json) {
    final components = json['components'] ?? {};
    return AirQualityModel(
      aqi: json['main']['aqi'] ?? 1,
      co: (components['co'] ?? 0).toDouble(),
      no2: (components['no2'] ?? 0).toDouble(),
      o3: (components['o3'] ?? 0).toDouble(),
      so2: (components['so2'] ?? 0).toDouble(),
      pm2_5: (components['pm2_5'] ?? 0).toDouble(),
      pm10: (components['pm10'] ?? 0).toDouble(),
      dateTime: DateTime.fromMillisecondsSinceEpoch(json['dt'] * 1000),
    );
  }

  String getAQILevel() {
    switch (aqi) {
      case 1:
        return 'Good';
      case 2:
        return 'Fair';
      case 3:
        return 'Moderate';
      case 4:
        return 'Poor';
      case 5:
        return 'Very Poor';
      default:
        return 'Unknown';
    }
  }

  String getHealthAdvice() {
    switch (aqi) {
      case 1:
        return 'Air quality is good. Enjoy outdoor activities!';
      case 2:
        return 'Air quality is acceptable for most people.';
      case 3:
        return 'Sensitive groups should reduce prolonged outdoor exertion.';
      case 4:
        return 'Everyone should reduce outdoor physical activity.';
      case 5:
        return 'Avoid outdoor activities. Stay indoors if possible.';
      default:
        return 'No data available.';
    }
  }
}
