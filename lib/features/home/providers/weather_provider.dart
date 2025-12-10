import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/models/weather_model.dart';
import '../../../data/services/api_service.dart';
import '../../../data/services/location_service.dart';

class WeatherProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final LocationService _locationService = LocationService();

  WeatherModel? _currentWeather;
  Map<String, dynamic>? _forecast;
  bool _isLoading = false;
  String? _error;
  String _temperatureUnit = 'celsius';

  WeatherModel? get currentWeather => _currentWeather;
  Map<String, dynamic>? get forecast => _forecast;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get temperatureUnit => _temperatureUnit;

  Future<void> loadWeatherByCity(String city) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Get weather
      final weather = await _apiService.getCurrentWeather(city);
      _currentWeather = weather;

      // Get forecast data
      _forecast = await _apiService.getExtendedForecast(
        weather.lat,
        weather.lon,
      );

      // Save last city
      await _saveLastCity(city);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadWeatherByLocation() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final position = await _locationService.getCurrentLocation();

      _currentWeather = await _apiService.getCurrentWeatherByCoords(
        position.latitude,
        position.longitude,
      );

      _forecast = await _apiService.getExtendedForecast(
        position.latitude,
        position.longitude,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshWeather() async {
    if (_currentWeather != null) {
      await loadWeatherByCity(_currentWeather!.cityName);
    }
  }

  void toggleTemperatureUnit() {
    _temperatureUnit = _temperatureUnit == 'celsius'
        ? 'fahrenheit'
        : 'fahrenheit';
    notifyListeners();
  }

  double getTemperature(double celsius) {
    if (_temperatureUnit == 'fahrenheit') {
      return (celsius * 9 / 5) + 32;
    }
    return celsius;
  }

  String getTemperatureUnit() {
    return _temperatureUnit == 'celsius' ? '°C' : '°F';
  }

  Future<void> _saveLastCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_city', city);
  }

  Future<void> loadLastCity() async {
    final prefs = await SharedPreferences.getInstance();
    final lastCity = prefs.getString('last_city');

    if (lastCity != null) {
      await loadWeatherByCity(lastCity);
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
