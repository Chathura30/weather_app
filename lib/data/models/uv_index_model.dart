import 'dart:ui';

class UVIndexModel {
  final double value;
  final DateTime dateTime;

  UVIndexModel({required this.value, required this.dateTime});

  String getUVLevel() {
    if (value <= 2) return 'Low';
    if (value <= 5) return 'Moderate';
    if (value <= 7) return 'High';
    if (value <= 10) return 'Very High';
    return 'Extreme';
  }

  String getProtectionAdvice() {
    if (value <= 2) return 'No protection required';
    if (value <= 5) return 'Wear sunglasses and use SPF 30+';
    if (value <= 7)
      return 'Reduce sun exposure 10am-4pm. Wear protective clothing';
    if (value <= 10) return 'Minimize sun exposure. Full protection essential';
    return 'Avoid sun exposure. Stay indoors if possible';
  }

  Color getUVColor() {
    if (value <= 2) return const Color(0xFF4CAF50);
    if (value <= 5) return const Color(0xFFFDD835);
    if (value <= 7) return const Color(0xFFFF9800);
    if (value <= 10) return const Color(0xFFF44336);
    return const Color(0xFF9C27B0);
  }
}
