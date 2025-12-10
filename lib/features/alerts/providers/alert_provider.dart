import 'package:flutter/foundation.dart';
import 'package:weather_app/data/models/weather_alert_model.dart';
import 'package:weather_app/data/services/api_service.dart';
import 'package:weather_app/data/services/location_service.dart';

class AlertProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<WeatherAlertModel> _alerts = [];
  bool _isLoading = false;

  List<WeatherAlertModel> get alerts => _alerts;
  bool get isLoading => _isLoading;

  Future<void> loadAlerts() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Get current location
      final locationService = LocationService();
      final position = await locationService.getCurrentLocation();

      _alerts = await _apiService.getWeatherAlerts(
        position.latitude,
        position.longitude,
      );
    } catch (e) {
      print('Error loading alerts: $e');
      _alerts = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  void clearAlerts() {
    _alerts = [];
    notifyListeners();
  }
}
