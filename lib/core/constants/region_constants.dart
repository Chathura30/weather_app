// lib/core/constants/region_constants.dart
import 'package:weather_app/data/models/region_model.dart';

class RegionConstants {
  static final List<RegionModel> regions = [
    RegionModel(
      name: 'Asia Pacific',
      code: 'APAC',
      continent: 'Asia',
      countries: [
        'Japan',
        'Singapore',
        'Sydney',
        'Hong Kong',
        'Seoul',
        'Bangkok',
      ],
    ),
    RegionModel(
      name: 'Europe',
      code: 'EU',
      continent: 'Europe',
      countries: ['London', 'Paris', 'Berlin', 'Rome', 'Madrid', 'Amsterdam'],
    ),
    RegionModel(
      name: 'North America',
      code: 'NA',
      continent: 'North America',
      countries: [
        'New York',
        'Los Angeles',
        'Toronto',
        'Chicago',
        'Miami',
        'Vancouver',
      ],
    ),
    RegionModel(
      name: 'Middle East',
      code: 'ME',
      continent: 'Asia',
      countries: [
        'Dubai',
        'Riyadh',
        'Doha',
        'Abu Dhabi',
        'Kuwait City',
        'Muscat',
      ],
    ),
    RegionModel(
      name: 'South America',
      code: 'SA',
      continent: 'South America',
      countries: [
        'São Paulo',
        'Buenos Aires',
        'Rio de Janeiro',
        'Lima',
        'Santiago',
        'Bogotá',
      ],
    ),
    RegionModel(
      name: 'Africa',
      code: 'AF',
      continent: 'Africa',
      countries: [
        'Cairo',
        'Lagos',
        'Johannesburg',
        'Nairobi',
        'Casablanca',
        'Cape Town',
      ],
    ),
  ];
}
