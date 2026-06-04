import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final themeVM  = context.watch<ThemeViewModel>();
    final isDark   = themeVM.isDark;
    final current  = ModalRoute.of(context)?.settings.name ?? '/home';

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            // ── Header ──
            Container(
              width:   double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [AppColors.darkCard, AppColors.darkBackground]
                      : [AppColors.primary, AppColors.primary.withOpacity(0.8)],
                  begin: Alignment.topLeft,
                  end:   Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('🌍', style: TextStyle(fontSize: 40)),
                  const SizedBox(height: 8),
                  Text(
                    AppStrings.appName,
                    style: TextStyle(
                      color:      isDark ? AppColors.darkText : Colors.white,
                      fontSize:   22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    AppStrings.appTagline,
                    style: TextStyle(
                      color: isDark
                          ? AppColors.darkSubText
                          : Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // ── Navigation ──
            _DrawerItem(
              icon:     Icons.home_rounded,
              label:    AppStrings.home,
              route:    '/home',
              current:  current,
            ),
            _DrawerItem(
              icon:     Icons.search_rounded,
              label:    AppStrings.search,
              route:    '/search',
              current:  current,
            ),
            _DrawerItem(
              icon:     Icons.public_rounded,
              label:    AppStrings.regions,
              route:    '/regions',
              current:  current,
            ),
            _DrawerItem(
              icon:     Icons.favorite_rounded,
              label:    AppStrings.favorites,
              route:    '/favorites',
              current:  current,
            ),

            const Spacer(),
            const Divider(),

            // ── Dark Mode ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Icon(
                    isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    color: isDark ? AppColors.primaryDark : AppColors.primary,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    AppStrings.darkMode,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Spacer(),
                  Switch(
                    value:    isDark,
                    onChanged: (_) => themeVM.toggle(),
                    activeColor: AppColors.primaryDark,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String   label;
  final String   route;
  final String   current;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.current,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = current == route;
    return ListTile(
      leading: Icon(
        icon,
        color: isActive ? AppColors.primary : null,
      ),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          color:      isActive ? AppColors.primary : null,
        ),
      ),
      selected:          isActive,
      selectedTileColor: AppColors.primary.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onTap: () {
        Navigator.pop(context);
        if (!isActive) Navigator.pushReplacementNamed(context, route);
      },
    );
  }
}