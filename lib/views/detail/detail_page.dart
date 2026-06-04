import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../viewmodels/detail_viewmodel.dart';

class DetailPage extends StatefulWidget {
  final String cca3;
  const DetailPage({super.key, required this.cca3});
  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late final DetailViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = DetailViewModel();
    _vm.load(widget.cca3);
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _vm,
      child: Scaffold(
        body: Consumer<DetailViewModel>(
          builder: (_, vm, __) {
            if (vm.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (vm.country == null) {
              return const Center(child: Text('Pays introuvable'));
            }
            final c = vm.country!;
            return CustomScrollView(
              slivers: [
                // ── SliverAppBar avec flag ──
                SliverAppBar(
                  expandedHeight: 220,
                  pinned: true,
                  actions: [
                    IconButton(
                      icon: Icon(
                        c.isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: AppColors.favoriteRed,
                      ),
                      onPressed: vm.toggleFavorite,
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: CachedNetworkImage(
                      imageUrl: c.flagUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        color: Colors.grey[300],
                        child: const Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        color: Colors.grey[300],
                        child: const Center(
                          child: Text('🏳️', style: TextStyle(fontSize: 48)),
                        ),
                      ),
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Nom officiel ──
                        Text(
                          c.commonName,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          c.officialName,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),

                        const SizedBox(height: 24),

                        // ── Info Grid ──
                        _InfoGrid(country: c),

                        const SizedBox(height: 24),

                        // ── Langues ──
                        _InfoSection(
                          title: AppStrings.languages,
                          chips: c.languages,
                          color: AppColors.primary,
                        ),

                        const SizedBox(height: 16),

                        // ── Monnaies ──
                        _InfoSection(
                          title: AppStrings.currencies,
                          chips: c.currencies,
                          color: AppColors.success,
                        ),

                        const SizedBox(height: 24),

                        // ── Pays voisins ──
                        Text(
                          AppStrings.neighbors,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),

                        if (vm.neighbors.isEmpty)
                          Text(
                            AppStrings.noNeighbors,
                            style: Theme.of(context).textTheme.bodyMedium,
                          )
                        else
                          SizedBox(
                            height: 36,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: vm.neighbors.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (_, i) {
                                final n = vm.neighbors[i];
                                return ActionChip(
                                  label: Text(n.commonName),
                                  onPressed: () {
                                    final newVm = DetailViewModel();
                                    newVm.load(n.cca3);
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            DetailPage(cca3: n.cca3),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),

                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// grids et sections d'infos
class _InfoGrid extends StatelessWidget {
  final dynamic country;
  const _InfoGrid({required this.country});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 2.2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        _InfoTile(Icons.location_city_rounded, AppStrings.capital,
            country.capital),
        _InfoTile(Icons.people_rounded, AppStrings.population,
            country.formattedPopulation),
        _InfoTile(Icons.public_rounded, AppStrings.region, country.region),
        _InfoTile(Icons.map_rounded, AppStrings.subRegion, country.subregion),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoTile(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                      fontSize: 10, color: AppColors.primary),
                ),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  final String title;
  final List<String> chips;
  final Color color;
  const _InfoSection({
    required this.title,
    required this.chips,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: chips
              .map((chip) => Chip(
                    label: Text(chip),
                    backgroundColor: color.withOpacity(0.1),
                    labelStyle: TextStyle(color: color, fontSize: 12),
                    side: BorderSide(color: color.withOpacity(0.3)),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ))
              .toList(),
        ),
      ],
    );
  }
  
}