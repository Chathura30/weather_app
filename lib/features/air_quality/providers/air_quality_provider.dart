import 'package:flutter/foundation.dart';
import 'package:weather_app/data/models/air_quality_model.dart';
import 'package:weather_app/data/services/api_service.dart';
import 'package:weather_app/data/services/location_service.dart';

class AirQualityProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  AirQualityModel? _airQuality;
  bool _isLoading = false;

  AirQualityModel? get airQuality => _airQuality;
  bool get isLoading => _isLoading;

  Future<void> loadAirQuality() async {
    _isLoading = true;
    notifyListeners();

    try {
      final locationService = LocationService();
      final position = await locationService.getCurrentLocation();

      _airQuality = await _apiService.getAirQuality(
        position.latitude,
        position.longitude,
      );
    } catch (e) {
      print('Error loading air quality: $e');
    }

    _isLoading = false;
    notifyListeners();
  }
}
