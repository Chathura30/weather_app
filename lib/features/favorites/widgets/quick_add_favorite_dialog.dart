import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/weather_model.dart';
import '../providers/favorites_provider.dart';

class QuickAddFavoriteDialog extends StatefulWidget {
  final WeatherModel weather;

  const QuickAddFavoriteDialog({super.key, required this.weather});

  @override
  State<QuickAddFavoriteDialog> createState() => _QuickAddFavoriteDialogState();
}

class _QuickAddFavoriteDialogState extends State<QuickAddFavoriteDialog> {
  String _selectedLabel = 'Custom';
  final _customLabelController = TextEditingController();
  bool _isLoading = false;

  final List<Map<String, dynamic>> _quickLabels = [
    {'label': 'Home', 'icon': Icons.home, 'color': Color(0xFF4CAF50)},
    {'label': 'Work', 'icon': Icons.work, 'color': Color(0xFF2196F3)},
    {'label': 'School', 'icon': Icons.school, 'color': Color(0xFF9C27B0)},
    {'label': 'Gym', 'icon': Icons.fitness_center, 'color': Color(0xFFFF5722)},
    {'label': 'Custom', 'icon': Icons.location_on, 'color': Color(0xFF607D8B)},
  ];

  @override
  void dispose() {
    _customLabelController.dispose();
    super.dispose();
  }

  Future<void> _addToFavorites() async {
    setState(() => _isLoading = true);

    final customLabel = _selectedLabel == 'Custom'
        ? _customLabelController.text.trim()
        : null;

    if (_selectedLabel == 'Custom' &&
        (customLabel == null || customLabel.isEmpty)) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a custom label'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    final success = await context
        .read<FavoritesProvider>()
        .addFavoriteFromWeather(
          widget.weather,
          label: _selectedLabel,
          customLabel: customLabel,
        );

    setState(() => _isLoading = false);

    if (success && mounted) {
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${widget.weather.cityName} added as ${_selectedLabel == 'Custom' ? customLabel : _selectedLabel}!',
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This city is already in favorites'),
          backgroundColor: AppColors.warning,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary.withOpacity(0.05),
              AppColors.secondary.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header with city info
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Image.network(
                      widget.weather.getIconUrl(),
                      height: 60,
                      width: 60,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.weather.cityName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${widget.weather.temperature.round()}° • ${widget.weather.description}',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Title
              const Text(
                'Save this location as',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 20),

              // Quick Label Selection (Grid)
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 1,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: _quickLabels.length,
                itemBuilder: (context, index) {
                  final labelData = _quickLabels[index];
                  final isSelected = _selectedLabel == labelData['label'];

                  return InkWell(
                    onTap: () {
                      setState(() {
                        _selectedLabel = labelData['label'];
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? (labelData['color'] as Color).withOpacity(0.15)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? labelData['color'] as Color
                              : Colors.grey[300]!,
                          width: isSelected ? 2 : 1,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: (labelData['color'] as Color)
                                      .withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            labelData['icon'] as IconData,
                            color: labelData['color'] as Color,
                            size: 32,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            labelData['label'] as String,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: isSelected
                                  ? labelData['color'] as Color
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              // Custom Label Input
              if (_selectedLabel == 'Custom') ...[
                const SizedBox(height: 20),
                TextField(
                  controller: _customLabelController,
                  decoration: InputDecoration(
                    labelText: 'Enter custom label',
                    hintText: 'e.g., Beach House, Cafe',
                    prefixIcon: const Icon(Icons.edit),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  textCapitalization: TextCapitalization.words,
                  autofocus: true,
                ),
              ],

              const SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isLoading
                          ? null
                          : () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : _addToFavorites,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.favorite),
                      label: const Text('Add to Favorites'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
