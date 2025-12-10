import 'package:flutter/foundation.dart';
import 'package:weather_app/core/constants/region_constants.dart';
import 'package:weather_app/data/models/region_model.dart';
import 'package:weather_app/data/models/weather_model.dart';
import 'package:weather_app/data/services/api_service.dart';

class RegionProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  Map<String, WeatherModel> _cityWeatherMap = {};
  bool _isLoading = false;

  Map<String, WeatherModel> get cityWeatherMap => _cityWeatherMap;
  bool get isLoading => _isLoading;

  WeatherModel? getWeatherForCity(String city) {
    return _cityWeatherMap[city];
  }

  Future<void> loadRegionWeather(RegionModel region) async {
    _isLoading = true;
    notifyListeners();

    try {
      final weatherList = await _apiService.getWeatherForCities(
        region.countries,
      );

      for (var weather in weatherList) {
        _cityWeatherMap[weather.cityName] = weather;
      }
    } catch (e) {
      print('Error loading region weather: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadAllRegions() async {
    for (var region in RegionConstants.regions) {
      await loadRegionWeather(region);
    }
  }
}
