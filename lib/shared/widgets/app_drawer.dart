import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../routes/app_router.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final settings = ref.watch(settingsProvider);
    final isDark = settings.themeMode == ThemeMode.dark;
    final isAr = settings.locale.languageCode == 'ar';
    final theme = Theme.of(context);

    return Drawer(
      child: Column(
        children: [
          _DrawerHeader(auth: auth, isAr: isAr),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _DrawerItem(
                  icon: Icons.home_rounded,
                  label: isAr ? 'الرئيسية' : 'Home',
                  onTap: () => _navigate(context, AppRoutes.home),
                ),
                _DrawerItem(
                  icon: Icons.navigation_rounded,
                  label: isAr ? 'بدء رحلة' : 'Start Trip',
                  onTap: () => _navigate(context, AppRoutes.maps),
                  highlight: true,
                ),
                _DrawerItem(
                  icon: Icons.map_rounded,
                  label: isAr ? 'الخرائط' : 'Maps',
                  onTap: () => _navigate(context, AppRoutes.maps),
                ),
                _DrawerItem(
                  icon: Icons.explore_rounded,
                  label: isAr ? 'القبلة' : 'Qibla',
                  onTap: () => _navigate(context, AppRoutes.qibla),
                ),
                _DrawerItem(
                  icon: Icons.menu_book_rounded,
                  label: isAr ? 'الأدعية والأذكار' : 'Duas & Dhikr',
                  onTap: () => _navigate(context, AppRoutes.duas),
                ),
                _DrawerItem(
                  icon: Icons.access_time_rounded,
                  label: isAr ? 'أوقات الصلاة' : 'Prayer Times',
                  onTap: () => _navigate(context, AppRoutes.prayers),
                ),
                _DrawerItem(
                  icon: Icons.bookmark_rounded,
                  label: isAr ? 'الرحلات المحفوظة' : 'Saved Trips',
                  onTap: () => _navigate(context, AppRoutes.trips),
                ),
                _DrawerItem(
                  icon: Icons.shield_rounded,
                  label: isAr ? 'وضع القيادة الآمن' : 'Safety Mode',
                  onTap: () => _navigate(context, AppRoutes.safetyMode),
                  isAccent: true,
                ),
                const Divider(indent: 16, endIndent: 16),
                _DrawerItem(
                  icon: Icons.download_rounded,
                  label: isAr ? 'خرائط بدون إنترنت' : 'Offline Maps',
                  onTap: () {},
                ),
                SwitchListTile(
                  secondary: Icon(
                    isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    isAr ? 'الوضع الليلي' : 'Dark Mode',
                    style: theme.textTheme.bodyMedium,
                  ),
                  value: isDark,
                  activeColor: AppColors.primary,
                  onChanged: (_) =>
                      ref.read(settingsProvider.notifier).toggleTheme(),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                ListTile(
                  leading: const Icon(Icons.language_rounded,
                      color: AppColors.primary),
                  title: Text(
                    isAr ? 'اللغة' : 'Language',
                    style: theme.textTheme.bodyMedium,
                  ),
                  trailing: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isAr ? 'العربية' : 'English',
                      style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  onTap: () {
                    ref
                        .read(settingsProvider.notifier)
                        .setLanguage(isAr ? 'en' : 'ar');
                  },
                ),
                const Divider(indent: 16, endIndent: 16),
                _DrawerItem(
                  icon: Icons.contact_support_rounded,
                  label: isAr ? 'التواصل مع المطور' : 'Contact Developer',
                  onTap: () =>
                      _navigate(context, AppRoutes.developerContact),
                ),
                _DrawerItem(
                  icon: Icons.info_outline_rounded,
                  label: isAr ? 'حول التطبيق' : 'About',
                  onTap: () => _navigate(context, AppRoutes.about),
                ),
              ],
            ),
          ),
          _DrawerFooter(isAr: isAr),
        ],
      ),
    );
  }

  void _navigate(BuildContext context, String route) {
    Navigator.pop(context);
    context.go(route);
  }
}

class _DrawerHeader extends StatelessWidget {
  final AuthState auth;
  final bool isAr;

  const _DrawerHeader({required this.auth, required this.isAr});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 16, 16, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryLight],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.2),
                  border: Border.all(color: Colors.white30, width: 2),
                ),
                child: auth.isLoggedIn && auth.user?.photoUrl != null
                    ? ClipOval(
                        child: Image.network(auth.user!.photoUrl!,
                            fit: BoxFit.cover))
                    : const Icon(Icons.person_rounded,
                        color: Colors.white, size: 32),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      auth.isLoggedIn
                          ? (auth.user?.displayName ?? '')
                          : (isAr ? 'المتابعة كضيف' : 'Guest User'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (auth.isLoggedIn)
                      Text(
                        auth.user?.email ?? '',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.explore_outlined,
                    color: Colors.white, size: 18),
                const SizedBox(width: 6),
                Text(
                  isAr ? 'رحلة آمنة' : 'Safe Journey',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlight;
  final bool isAccent;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlight = false,
    this.isAccent = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isAccent
        ? AppColors.warning
        : highlight
            ? AppColors.primary
            : AppColors.primary;

    return ListTile(
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: highlight || isAccent ? FontWeight.w700 : FontWeight.w500,
          color: isAccent ? AppColors.warning : null,
        ),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
    );
  }
}

class _DrawerFooter extends StatelessWidget {
  final bool isAr;

  const _DrawerFooter({required this.isAr});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Divider(),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${isAr ? 'الإصدار' : 'Version'} ${AppConstants.appVersion}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                AppConstants.developerName,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${isAr ? 'آخر تحديث' : 'Last update'}: ${AppConstants.lastUpdate}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
