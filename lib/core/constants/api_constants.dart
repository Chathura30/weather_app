class ApiConstants {
  static const String apiKey = '90c09447503097451d5eeeb8010b78ae';
  static const String baseUrl = 'https://api.openweathermap.org/data/2.5';

  // Endpoints
  static const String currentWeather = '/weather';
  static const String forecast = '/forecast';
  static const String oneCall = '/onecall';

  // Query Parameters
  static const String units = 'metric'; // or 'imperial'

  // Build URL helpers
  static String getCurrentWeatherUrl(String city) {
    return '$baseUrl$currentWeather?q=$city&appid=$apiKey&units=$units';
  }

  static String getCurrentWeatherByCoords(double lat, double lon) {
    return '$baseUrl$currentWeather?lat=$lat&lon=$lon&appid=$apiKey&units=$units';
  }

  static String getForecastUrl(String city) {
    return '$baseUrl$forecast?q=$city&appid=$apiKey&units=$units';
  }

  static String getForecastByCoords(double lat, double lon) {
    return '$baseUrl$forecast?lat=$lat&lon=$lon&appid=$apiKey&units=$units';
  }
}
