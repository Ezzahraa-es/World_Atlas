import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../viewmodels/region_viewmodel.dart';
import '../widgets/app_drawer.dart';
import '../widgets/country_card.dart';
import '../widgets/loading_widget.dart';

class RegionPage extends StatefulWidget {
  const RegionPage({super.key});
  @override
  State<RegionPage> createState() => _RegionPageState();
}

class _RegionPageState extends State<RegionPage> {
  static const Map<String, String> _regionEmojis = {
    'Africa':   '🌍',
    'Americas': '🌎',
    'Asia':     '🌏',
    'Europe':   '🏰',
    'Oceania':  '🏝️',
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RegionViewModel>().selectRegion('Africa');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(title: const Text(AppStrings.regions)),
      body: Consumer<RegionViewModel>(
        builder: (_, vm, __) {
          return Column(
            children: [
              // region selector
              SizedBox(
                height: 56,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  itemCount:     RegionViewModel.regions.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final r = RegionViewModel.regions[i];
                    return ChoiceChip(
                      label: Text(
                          '${_regionEmojis[r] ?? ''} $r'),
                      selected: vm.selected == r,
                      onSelected: (_) => vm.selectRegion(r),
                      selectedColor:   AppColors.primary,
                      labelStyle: TextStyle(
                        color: vm.selected == r
                            ? Colors.white
                            : null,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  },
                ),
              ),

              // grid des pays
              Expanded(
                child: vm.isLoading
                    ? const LoadingGrid()
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount:   2,
                          childAspectRatio: 0.78,
                          crossAxisSpacing: 12,
                          mainAxisSpacing:  12,
                        ),
                        itemCount:   vm.countries.length,
                        itemBuilder: (_, i) =>
                            CountryCard(country: vm.countries[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}