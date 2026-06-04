import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../widgets/app_drawer.dart';
import '../widgets/country_card.dart';
import '../widgets/loading_widget.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeViewModel>().loadCountries();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      body: Consumer<HomeViewModel>(
        builder: (_, vm, __) {
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                floating:    true,
                snap:        true,
                title:       const Text(AppStrings.appName),
                actions: [
                  IconButton(
                    icon:    const Icon(Icons.search_rounded),
                    onPressed: () =>
                        Navigator.pushNamed(context, '/search'),
                  ),
                ],
              ),

              // offline
              if (vm.isOffline)
                SliverToBoxAdapter(
                  child: Container(
                    color:   AppColors.accent.withOpacity(0.15),
                    padding: const EdgeInsets.symmetric(
                        vertical: 8, horizontal: 16),
                    child: Row(
                      children: [
                        const Icon(Icons.wifi_off_rounded,
                            size: 16, color: AppColors.accent),
                        const SizedBox(width: 8),
                        Text(
                          AppStrings.offlineMsg,
                          style: const TextStyle(
                              color: AppColors.accent, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),

              // count
              if (!vm.isLoading && vm.error == null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                    child: Text(
                      '${vm.countries.length} ${AppStrings.countriesFound}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ),

              // content
              if (vm.isLoading)
                const SliverFillRemaining(child: LoadingGrid())
              else if (vm.error != null)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline,
                            size: 48, color: AppColors.error),
                        const SizedBox(height: 12),
                        Text(vm.error!),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: vm.loadCountries,
                          child: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => CountryCard(country: vm.countries[i]),
                      childCount: vm.countries.length,
                    ),
                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount:   2,
                      childAspectRatio: 0.78,
                      crossAxisSpacing: 12,
                      mainAxisSpacing:  12,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}