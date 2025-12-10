import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:convert';
import '../../../data/models/weather_model.dart';
import '../../../data/models/favorite_location_model.dart';
import '../../../data/services/api_service.dart';

class FavoritesProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  Box<FavoriteLocation>? _favoritesBox;
  Map<String, WeatherModel> _favoriteWeatherData = {};
  bool _isLoading = false;
  bool _isInitialized = false;

  List<FavoriteLocation> _favoriteLocations = [];

  List<FavoriteLocation> get favoriteLocations => _favoriteLocations;
  Map<String, WeatherModel> get favoriteWeatherData => _favoriteWeatherData;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;

  // Initialize Hive
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _favoritesBox = await Hive.openBox<FavoriteLocation>('favorites');
      await loadFavorites();
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      print('Error initializing favorites: $e');
    }
  }

  // CREATE: Add new favorite location
  Future<bool> addFavorite(
    String cityName,
    String country,
    double lat,
    double lon, {
    String label = 'Custom',
    String? customLabel,
  }) async {
    try {
      if (_favoritesBox == null) {
        await initialize();
        if (_favoritesBox == null) return false;
      }

      // Check if already exists
      if (isFavoriteByCity(cityName)) {
        return false;
      }

      final favorite = FavoriteLocation.fromWeather(
        cityName,
        country,
        lat,
        lon,
        label: label,
        customLabel: customLabel,
      );

      await _favoritesBox!.put(favorite.id, favorite);
      await loadFavorites();
      await _loadWeatherForLocation(favorite);

      notifyListeners();
      return true;
    } catch (e) {
      print('Error adding favorite: $e');
      return false;
    }
  }

  // CREATE: Add from current weather
  Future<bool> addFavoriteFromWeather(
    WeatherModel weather, {
    String label = 'Custom',
    String? customLabel,
  }) async {
    return await addFavorite(
      weather.cityName,
      weather.country,
      weather.lat,
      weather.lon,
      label: label,
      customLabel: customLabel,
    );
  }

  // READ: Load all favorites
  Future<void> loadFavorites() async {
    try {
      if (_favoritesBox == null) return;
      _favoriteLocations = _favoritesBox!.values.toList();

      // Sort: pinned first, then by order, then by addedAt
      _favoriteLocations.sort((a, b) {
        if (a.isPinned && !b.isPinned) return -1;
        if (!a.isPinned && b.isPinned) return 1;
        if (a.order != null && b.order != null) {
          return a.order!.compareTo(b.order!);
        }
        return b.addedAt.compareTo(a.addedAt);
      });

      notifyListeners();
    } catch (e) {
      print('Error loading favorites: $e');
    }
  }

  // READ: Get favorite by ID
  FavoriteLocation? getFavoriteById(String id) {
    try {
      return _favoritesBox?.get(id);
    } catch (e) {
      print('Error getting favorite: $e');
      return null;
    }
  }

  // READ: Get favorite by city name
  FavoriteLocation? getFavoriteByCity(String cityName) {
    try {
      return _favoriteLocations.firstWhere(
        (fav) => fav.cityName.toLowerCase() == cityName.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  // UPDATE: Update favorite location
  Future<bool> updateFavorite(
    String id, {
    String? label,
    String? customLabel,
    bool? isPinned,
  }) async {
    try {
      if (_favoritesBox == null) return false;
      final favorite = _favoritesBox!.get(id);
      if (favorite == null) return false;

      final updated = favorite.copyWith(
        label: label,
        customLabel: customLabel,
        isPinned: isPinned,
        lastUpdated: DateTime.now(),
      );

      await _favoritesBox!.put(id, updated);
      await loadFavorites();
      notifyListeners();
      return true;
    } catch (e) {
      print('Error updating favorite: $e');
      return false;
    }
  }

  // UPDATE: Update label for city
  Future<bool> updateLabelByCity(
    String cityName, {
    required String label,
    String? customLabel,
  }) async {
    try {
      final favorite = getFavoriteByCity(cityName);
      if (favorite == null) return false;

      return await updateFavorite(
        favorite.id,
        label: label,
        customLabel: customLabel,
      );
    } catch (e) {
      print('Error updating label: $e');
      return false;
    }
  }

  // UPDATE: Toggle pin status
  Future<bool> togglePin(String id) async {
    try {
      if (_favoritesBox == null) return false;
      final favorite = _favoritesBox!.get(id);
      if (favorite == null) return false;

      return await updateFavorite(id, isPinned: !favorite.isPinned);
    } catch (e) {
      print('Error toggling pin: $e');
      return false;
    }
  }

  // UPDATE: Reorder favorites
  Future<void> reorderFavorites(int oldIndex, int newIndex) async {
    try {
      if (_favoritesBox == null) return;
      if (newIndex > oldIndex) newIndex--;

      final item = _favoriteLocations.removeAt(oldIndex);
      _favoriteLocations.insert(newIndex, item);

      // Update order for all items
      for (int i = 0; i < _favoriteLocations.length; i++) {
        final updated = _favoriteLocations[i].copyWith(order: i);
        await _favoritesBox!.put(updated.id, updated);
        _favoriteLocations[i] = updated;
      }

      notifyListeners();
    } catch (e) {
      print('Error reordering favorites: $e');
    }
  }

  // DELETE: Remove favorite
  Future<bool> removeFavorite(String id) async {
    try {
      if (_favoritesBox == null) return false;
      final favorite = _favoritesBox!.get(id);
      if (favorite == null) return false;

      await _favoritesBox!.delete(id);
      _favoriteWeatherData.remove(favorite.cityName);
      await loadFavorites();
      notifyListeners();
      return true;
    } catch (e) {
      print('Error removing favorite: $e');
      return false;
    }
  }

  // DELETE: Remove by city name
  Future<bool> removeFavoriteByCity(String cityName) async {
    try {
      final favorite = getFavoriteByCity(cityName);
      if (favorite == null) return false;

      return await removeFavorite(favorite.id);
    } catch (e) {
      print('Error removing favorite by city: $e');
      return false;
    }
  }

  // DELETE: Clear all favorites
  Future<void> clearAllFavorites() async {
    try {
      if (_favoritesBox == null) return;
      await _favoritesBox!.clear();
      _favoriteLocations.clear();
      _favoriteWeatherData.clear();
      notifyListeners();
    } catch (e) {
      print('Error clearing favorites: $e');
    }
  }

  // Check if city is favorite
  bool isFavoriteByCity(String cityName) {
    return _favoriteLocations.any(
      (fav) => fav.cityName.toLowerCase() == cityName.toLowerCase(),
    );
  }

  // Toggle favorite (smart add/remove)
  Future<bool> toggleFavorite(String cityName) async {
    try {
      if (isFavoriteByCity(cityName)) {
        return await removeFavoriteByCity(cityName);
      } else {
        // Get current weather to add
        final weather = await _apiService.getCurrentWeather(cityName);
        return await addFavoriteFromWeather(weather);
      }
    } catch (e) {
      print('Error toggling favorite: $e');
      return false;
    }
  }

  // Get weather for specific location
  WeatherModel? getWeatherForCity(String cityName) {
    return _favoriteWeatherData[cityName];
  }

  // Refresh all favorites weather
  Future<void> refreshFavorites() async {
    _isLoading = true;
    notifyListeners();

    for (var favorite in _favoriteLocations) {
      await _loadWeatherForLocation(favorite);
    }

    _isLoading = false;
    notifyListeners();
  }

  // Load weather for single location
  Future<void> _loadWeatherForLocation(FavoriteLocation location) async {
    try {
      final weather = await _apiService.getCurrentWeatherByCoords(
        location.latitude,
        location.longitude,
      );
      _favoriteWeatherData[location.cityName] = weather;
    } catch (e) {
      print('Error loading weather for ${location.cityName}: $e');
    }
  }

  // Get favorites by label
  List<FavoriteLocation> getFavoritesByLabel(String label) {
    return _favoriteLocations.where((fav) => fav.label == label).toList();
  }

  // Get pinned favorites
  List<FavoriteLocation> getPinnedFavorites() {
    return _favoriteLocations.where((fav) => fav.isPinned).toList();
  }

  // Export favorites to JSON
  String exportFavorites() {
    final data = _favoriteLocations.map((fav) => fav.toJson()).toList();
    return jsonEncode(data);
  }

  // Import favorites from JSON
  Future<void> importFavorites(String jsonString) async {
    try {
      if (_favoritesBox == null) return;
      final List<dynamic> data = jsonDecode(jsonString);

      for (var item in data) {
        final favorite = FavoriteLocation.fromJson(item);
        await _favoritesBox!.put(favorite.id, favorite);
      }

      await loadFavorites();
      await refreshFavorites();
    } catch (e) {
      print('Error importing favorites: $e');
    }
  }

  @override
  void dispose() {
    _favoritesBox?.close();
    super.dispose();
  }

  bool isFavorite(String cityName) {
    return isFavoriteByCity(cityName);
  }
}
