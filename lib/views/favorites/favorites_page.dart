import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../viewmodels/favorites_viewmodel.dart';
import '../widgets/app_drawer.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});
  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FavoritesViewModel>().loadFavorites();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(title: const Text(AppStrings.favorites)),
      body: Consumer<FavoritesViewModel>(
        builder: (_, vm, __) {
          if (vm.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (vm.favorites.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('❤️', style: TextStyle(fontSize: 60)),
                  const SizedBox(height: 16),
                  Text(AppStrings.noFavorites,
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(AppStrings.addFavHint,
                      style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            );
          }
          return ListView.separated(
            padding:          const EdgeInsets.all(16),
            itemCount:        vm.favorites.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final c = vm.favorites[i];
              return Dismissible(
                key:        Key(c.cca3),
                direction:  DismissDirection.endToStart,
                onDismissed: (_) => vm.remove(c.cca3),
                background: Container(
                  alignment:    Alignment.centerRight,
                  padding:      const EdgeInsets.only(right: 20),
                  decoration:   BoxDecoration(
                    color:        AppColors.error,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.delete_rounded,
                      color: Colors.white, size: 28),
                ),
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CachedNetworkImage(
                        imageUrl: c.flagUrl,
                        width: 60, height: 40,
                        fit:  BoxFit.cover,
                      ),
                    ),
                    title: Text(c.commonName,
                        style: Theme.of(context).textTheme.titleMedium),
                    subtitle: Text('${c.capital} · ${c.region}',
                        style: Theme.of(context).textTheme.bodyMedium),
                    trailing: const Icon(Icons.favorite_rounded,
                        color: AppColors.favoriteRed),
                    onTap: () => Navigator.pushNamed(
                        context, '/detail', arguments: c.cca3),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}