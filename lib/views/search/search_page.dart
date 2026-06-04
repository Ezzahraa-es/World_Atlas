import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../../core/constants/app_strings.dart';
import '../../viewmodels/search_viewmodel.dart';
import '../widgets/app_drawer.dart';
import '../widgets/country_card.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();
  Timer? _debounce;

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      context.read<SearchViewModel>().search(value);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text(AppStrings.search),
      ),
      body: Column(
        children: [
          // ── Search Bar ──
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller:  _controller,
              onChanged:   _onChanged,
              autofocus:   true,
              decoration:  InputDecoration(
                hintText:      AppStrings.searchHint,
                prefixIcon:    const Icon(Icons.search_rounded),
                suffixIcon: _controller.text.isNotEmpty
                    ? IconButton(
                        icon:     const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _controller.clear();
                          context.read<SearchViewModel>().clear();
                        },
                      )
                    : null,
              ),
            ),
          ),

          // ── Results ──
          Expanded(
            child: Consumer<SearchViewModel>(
              builder: (_, vm, __) {
                if (vm.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (vm.query.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('🔍', style: TextStyle(fontSize: 48)),
                        SizedBox(height: 12),
                        Text('Rechercher un pays par son nom'),
                      ],
                    ),
                  );
                }
                if (vm.results.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('😕', style: TextStyle(fontSize: 48)),
                        SizedBox(height: 12),
                        Text(AppStrings.noResults),
                      ],
                    ),
                  );
                }
                return GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount:   2,
                    childAspectRatio: 0.78,
                    crossAxisSpacing: 12,
                    mainAxisSpacing:  12,
                  ),
                  itemCount:   vm.results.length,
                  itemBuilder: (_, i) =>
                      CountryCard(country: vm.results[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}