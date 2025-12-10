import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_app/data/models/favorite_location_model.dart';
import 'package:weather_app/data/models/weather_model.dart';
import '../../../core/constants/app_colors.dart';
import '../providers/favorites_provider.dart';
import '../../home/providers/weather_provider.dart';
import '../widgets/add_favorite_dialog.dart';
import '../widgets/edit_label_dialog.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Consumer<FavoritesProvider>(
          builder: (context, favProvider, child) {
            if (!favProvider.isInitialized) {
              return const Center(child: CircularProgressIndicator());
            }

            if (favProvider.favoriteLocations.isEmpty) {
              return _buildEmptyState(context);
            }

            return RefreshIndicator(
              onRefresh: () => favProvider.refreshFavorites(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context, favProvider),
                  Expanded(
                    child: ReorderableListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: favProvider.favoriteLocations.length,
                      onReorder: (oldIndex, newIndex) {
                        favProvider.reorderFavorites(oldIndex, newIndex);
                      },
                      itemBuilder: (context, index) {
                        final favorite = favProvider.favoriteLocations[index];
                        final weather = favProvider.getWeatherForCity(
                          favorite.cityName,
                        );

                        return _FavoriteCard(
                          key: ValueKey(favorite.id),
                          favorite: favorite,
                          weather: weather,
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddFavoriteDialog(context),
        icon: const Icon(Icons.add_location_alt),
        label: const Text('Add Location'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  Widget _buildHeader(BuildContext context, FavoritesProvider provider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Favorites',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${provider.favoriteLocations.length} saved locations',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 14,
                ),
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.file_upload, color: Colors.white),
                onPressed: () => _showExportDialog(context, provider),
                tooltip: 'Export',
              ),
              if (provider.favoriteLocations.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.delete_sweep, color: Colors.white),
                  onPressed: () => _showClearDialog(context, provider),
                  tooltip: 'Clear All',
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAddFavoriteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const AddFavoriteDialog(),
    );
  }

  void _showExportDialog(BuildContext context, FavoritesProvider provider) {
    final exportData = provider.exportFavorites();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export Favorites'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Your favorites data:'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                exportData,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showClearDialog(BuildContext context, FavoritesProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Favorites?'),
        content: const Text(
          'This will remove all saved locations. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              provider.clearAllFavorites();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('All favorites cleared')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.favorite_border,
                size: 64,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'No Favorites Yet',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Add cities to your favorites to quickly check their weather',
              style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => _showAddFavoriteDialog(context),
              icon: const Icon(Icons.add_location_alt),
              label: const Text('Add Location'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Favorite Card Widget
class _FavoriteCard extends StatelessWidget {
  final FavoriteLocation favorite;
  final WeatherModel? weather;

  const _FavoriteCard({required Key key, required this.favorite, this.weather})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    final weatherProvider = context.read<WeatherProvider>();
    final favProvider = context.read<FavoritesProvider>();

    return Dismissible(
      key: Key(favorite.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Remove Favorite?'),
            content: Text('Remove ${favorite.cityName} from favorites?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Remove'),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) {
        favProvider.removeFavorite(favorite.id);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('${favorite.cityName} removed')));
      },
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white, size: 32),
      ),
      child: InkWell(
        onTap: () {
          weatherProvider.loadWeatherByCity(favorite.cityName);
          // Navigate to home or show details
        },
        onLongPress: () => _showEditDialog(context, favorite),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: weather != null
                ? AppColors.getWeatherGradient(weather!.main)
                : AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  // Label Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(favorite.getIcon(), color: Colors.white, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          favorite.getDisplayName(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  // Pin Button
                  IconButton(
                    icon: Icon(
                      favorite.isPinned
                          ? Icons.push_pin
                          : Icons.push_pin_outlined,
                      color: Colors.white,
                    ),
                    onPressed: () => favProvider.togglePin(favorite.id),
                  ),
                  // Edit Button
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.white),
                    onPressed: () => _showEditDialog(context, favorite),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          favorite.cityName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          favorite.country,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 14,
                          ),
                        ),
                        if (weather != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            weather!.description,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (weather != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            Image.network(
                              weather!.getIconUrl(),
                              height: 50,
                              width: 50,
                            ),
                            Text(
                              '${weatherProvider.getTemperature(weather!.temperature).round()}°',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            const Icon(
                              Icons.arrow_upward,
                              color: Colors.white,
                              size: 16,
                            ),
                            Text(
                              '${weatherProvider.getTemperature(weather!.tempMax).round()}°',
                              style: const TextStyle(color: Colors.white),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.arrow_downward,
                              color: Colors.white,
                              size: 16,
                            ),
                            Text(
                              '${weatherProvider.getTemperature(weather!.tempMin).round()}°',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                      ],
                    )
                  else
                    const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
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

  void _showEditDialog(BuildContext context, FavoriteLocation favorite) {
    showDialog(
      context: context,
      builder: (context) => EditLabelDialog(favorite: favorite),
    );
  }
}
