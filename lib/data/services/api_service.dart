import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';
import '../models/air_quality_model.dart';
import '../models/weather_alert_model.dart';
import '../../core/constants/api_constants.dart';

class ApiService {
  // Get current weather by city name
  Future<WeatherModel> getCurrentWeather(String city) async {
    try {
      final url = ApiConstants.getCurrentWeatherUrl(city);
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return WeatherModel.fromJson(data);
      } else {
        throw Exception('City not found or API error');
      }
    } catch (e) {
      throw Exception('Error fetching weather: $e');
    }
  }

  // Get current weather by coordinates
  Future<WeatherModel> getCurrentWeatherByCoords(double lat, double lon) async {
    try {
      final url = ApiConstants.getCurrentWeatherByCoords(lat, lon);
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return WeatherModel.fromJson(data);
      } else {
        throw Exception('Failed to load weather data');
      }
    } catch (e) {
      throw Exception('Error fetching weather: $e');
    }
  }

  // Get 16-day forecast
  Future<Map<String, dynamic>> getExtendedForecast(
    double lat,
    double lon,
  ) async {
    try {
      // Using free tier 5-day forecast as base
      final url = ApiConstants.getForecastByCoords(lat, lon);
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data;
      } else {
        throw Exception('Failed to load forecast data');
      }
    } catch (e) {
      throw Exception('Error fetching forecast: $e');
    }
  }

  // Get Air Quality data
  Future<AirQualityModel> getAirQuality(double lat, double lon) async {
    try {
      final url =
          '${ApiConstants.baseUrl}/air_pollution?lat=$lat&lon=$lon&appid=${ApiConstants.apiKey}';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['list'] != null && data['list'].isNotEmpty) {
          return AirQualityModel.fromJson(data['list'][0]);
        }
        throw Exception('No air quality data available');
      } else {
        throw Exception('Failed to load air quality data');
      }
    } catch (e) {
      throw Exception('Error fetching air quality: $e');
    }
  }

  // Get Weather Alerts (using One Call API)
  Future<List<WeatherAlertModel>> getWeatherAlerts(
    double lat,
    double lon,
  ) async {
    try {
      // One Call API endpoint
      final url =
          '${ApiConstants.baseUrl}/onecall?lat=$lat&lon=$lon&exclude=minutely,hourly&appid=${ApiConstants.apiKey}';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['alerts'] != null) {
          return (data['alerts'] as List)
              .map((alert) => WeatherAlertModel.fromJson(alert))
              .toList();
        }
        return [];
      } else {
        return [];
      }
    } catch (e) {
      print('Error fetching alerts: $e');
      return [];
    }
  }

  // Get UV Index (from One Call API)
  Future<double> getUVIndex(double lat, double lon) async {
    try {
      final url =
          '${ApiConstants.baseUrl}/onecall?lat=$lat&lon=$lon&exclude=minutely,hourly,alerts&appid=${ApiConstants.apiKey}';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return (data['current']['uvi'] ?? 0).toDouble();
      } else {
        return 0.0;
      }
    } catch (e) {
      print('Error fetching UV index: $e');
      return 0.0;
    }
  }

  // Get weather for multiple cities (for region filtering)
  Future<List<WeatherModel>> getWeatherForCities(List<String> cities) async {
    List<WeatherModel> weatherList = [];

    for (String city in cities) {
      try {
        final weather = await getCurrentWeather(city);
        weatherList.add(weather);
      } catch (e) {
        print('Error fetching weather for $city: $e');
      }
    }

    return weatherList;
  }

  // Search cities with suggestions
  Future<List<Map<String, dynamic>>> searchCities(String query) async {
    try {
      // Using Geocoding API for city search
      final url =
          'http://api.openweathermap.org/geo/1.0/direct?q=$query&limit=5&appid=${ApiConstants.apiKey}';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as List;
        return data
            .map(
              (city) => {
                'name': city['name'],
                'country': city['country'],
                'state': city['state'] ?? '',
                'lat': city['lat'],
                'lon': city['lon'],
              },
            )
            .toList();
      }
      return [];
    } catch (e) {
      print('Error searching cities: $e');
      return [];
    }
  }
}
