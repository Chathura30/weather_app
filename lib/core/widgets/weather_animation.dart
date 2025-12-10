// lib/core/widgets/weather_animation.dart

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class WeatherAnimation extends StatelessWidget {
  final String weatherCondition;
  final double size;

  const WeatherAnimation({
    Key? key,
    required this.weatherCondition,
    this.size = 200,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: size, height: size, child: _getAnimationWidget());
  }

  Widget _getAnimationWidget() {
    // You can download Lottie animations from:
    // https://lottiefiles.com/
    // For now, using network URLs as examples

    String animationUrl = _getAnimationUrl();

    return Lottie.network(
      animationUrl,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return _getFallbackIcon();
      },
    );
  }

  String _getAnimationUrl() {
    switch (weatherCondition.toLowerCase()) {
      case 'clear':
      case 'sunny':
        return 'https://assets2.lottiefiles.com/packages/lf20_hcae8yot.json'; // Sunny
      case 'rain':
      case 'drizzle':
        return 'https://assets9.lottiefiles.com/packages/lf20_vykycthw.json'; // Rain
      case 'clouds':
      case 'cloudy':
        return 'https://assets4.lottiefiles.com/packages/lf20_kxqws0fw.json'; // Cloudy
      case 'snow':
        return 'https://assets3.lottiefiles.com/packages/lf20_rlkjjtvd.json'; // Snow
      case 'thunderstorm':
        return 'https://assets1.lottiefiles.com/packages/lf20_ydo4csqz.json'; // Thunder
      case 'mist':
      case 'fog':
        return 'https://assets8.lottiefiles.com/packages/lf20_j8agwhpv.json'; // Fog
      default:
        return 'https://assets2.lottiefiles.com/packages/lf20_hcae8yot.json';
    }
  }

  Widget _getFallbackIcon() {
    IconData icon;
    Color color;

    switch (weatherCondition.toLowerCase()) {
      case 'clear':
      case 'sunny':
        icon = Icons.wb_sunny;
        color = const Color(0xFFFFA726);
        break;
      case 'rain':
      case 'drizzle':
        icon = Icons.grain;
        color = const Color(0xFF42A5F5);
        break;
      case 'clouds':
      case 'cloudy':
        icon = Icons.cloud;
        color = const Color(0xFF90A4AE);
        break;
      case 'snow':
        icon = Icons.ac_unit;
        color = const Color(0xFF81D4FA);
        break;
      case 'thunderstorm':
        icon = Icons.flash_on;
        color = const Color(0xFFFDD835);
        break;
      default:
        icon = Icons.wb_sunny;
        color = const Color(0xFFFFA726);
    }

    return Icon(icon, size: size * 0.6, color: color);
  }
}

// Animated weather background
class AnimatedWeatherBackground extends StatelessWidget {
  final String weatherCondition;
  final Widget child;

  const AnimatedWeatherBackground({
    Key? key,
    required this.weatherCondition,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(decoration: BoxDecoration(gradient: _getGradient())),
        if (weatherCondition.toLowerCase().contains('rain'))
          const RainAnimation(),
        if (weatherCondition.toLowerCase().contains('snow'))
          const SnowAnimation(),
        child,
      ],
    );
  }

  LinearGradient _getGradient() {
    switch (weatherCondition.toLowerCase()) {
      case 'clear':
      case 'sunny':
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4A90E2), Color(0xFF87CEEB)],
        );
      case 'rain':
      case 'drizzle':
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4A5568), Color(0xFF718096)],
        );
      case 'clouds':
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF94A3B8), Color(0xFFCBD5E1)],
        );
      default:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF6366F1), Color(0xFF06B6D4)],
        );
    }
  }
}

// Rain animation effect
class RainAnimation extends StatefulWidget {
  const RainAnimation({Key? key}) : super(key: key);

  @override
  State<RainAnimation> createState() => _RainAnimationState();
}

class _RainAnimationState extends State<RainAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: RainPainter(_controller.value),
          size: Size.infinite,
        );
      },
    );
  }
}

class RainPainter extends CustomPainter {
  final double animationValue;

  RainPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeWidth = 2;

    for (int i = 0; i < 50; i++) {
      final x = (i * 20.0) % size.width;
      final y = ((animationValue * size.height) + (i * 50)) % size.height;
      canvas.drawLine(Offset(x, y), Offset(x - 5, y + 20), paint);
    }
  }

  @override
  bool shouldRepaint(RainPainter oldDelegate) => true;
}

// Snow animation effect
class SnowAnimation extends StatefulWidget {
  const SnowAnimation({Key? key}) : super(key: key);

  @override
  State<SnowAnimation> createState() => _SnowAnimationState();
}

class _SnowAnimationState extends State<SnowAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: SnowPainter(_controller.value),
          size: Size.infinite,
        );
      },
    );
  }
}

class SnowPainter extends CustomPainter {
  final double animationValue;

  SnowPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.7)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 100; i++) {
      final x = (i * 15.0) % size.width;
      final y = ((animationValue * size.height) + (i * 30)) % size.height;
      canvas.drawCircle(Offset(x, y), 3, paint);
    }
  }

  @override
  bool shouldRepaint(SnowPainter oldDelegate) => true;
}
