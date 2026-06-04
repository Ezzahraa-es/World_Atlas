import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/theme/app_theme.dart';
import 'views/splash/splash_screen.dart';
import 'views/home/home_page.dart';
import 'views/search/search_page.dart';
import 'views/region/region_page.dart';
import 'views/favorites/favorites_page.dart';
import 'views/detail/detail_page.dart';

// ─── ThemeViewModel ───────────────────────
class ThemeViewModel extends ChangeNotifier {
  bool _isDark;
  ThemeViewModel(this._isDark);

  bool get isDark => _isDark;

  Future<void> toggle() async {
    _isDark = !_isDark;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDark', _isDark);
    notifyListeners();
  }
}

class WorldAtlasApp extends StatelessWidget {
  const WorldAtlasApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeVM = context.watch<ThemeViewModel>();
    return MaterialApp(
      title:        'WorldAtlas',
      debugShowCheckedModeBanner: false,
      theme:        AppTheme.lightTheme,
      darkTheme:    AppTheme.darkTheme,
      themeMode:    themeVM.isDark ? ThemeMode.dark : ThemeMode.light,
      initialRoute: '/',
      routes: {
        '/':         (_) => const SplashScreen(),
        '/home':     (_) => const HomePage(),
        '/search':   (_) => const SearchPage(),
        '/regions':  (_) => const RegionPage(),
        '/favorites':(_) => const FavoritesPage(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/detail') {
          final cca3 = settings.arguments as String;
          return MaterialPageRoute(
            builder: (_) => DetailPage(cca3: cca3),
          );
        }
        return null;
      },
    );
  }
}