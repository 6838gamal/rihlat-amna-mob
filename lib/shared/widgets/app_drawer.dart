import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../routes/app_router.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/connectivity_provider.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final settings = ref.watch(settingsProvider);
    final connectivity = ref.watch(connectivityProvider);
    final isDark = settings.themeMode == ThemeMode.dark;
    final isAr = settings.locale.languageCode == 'ar';

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Drawer(
        child: Column(
          children: [
            _DrawerHeader(auth: auth, isAr: isAr, isDark: isDark, isOnline: connectivity.isConnected),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  const SizedBox(height: 8),
                  _DrawerItem(icon: Icons.home_rounded, label: isAr ? 'الرئيسية' : 'Home', onTap: () => _go(context, AppRoutes.home)),
                  _DrawerItem(
                    icon: Icons.navigation_rounded,
                    label: isAr ? 'بدء رحلة' : 'Start Trip',
                    onTap: () => _go(context, AppRoutes.maps),
                    highlight: true,
                    color: AppColors.primary,
                  ),
                  _DrawerItem(icon: Icons.map_rounded, label: isAr ? 'الخرائط' : 'Maps', onTap: () => _go(context, AppRoutes.maps)),
                  _DrawerItem(icon: Icons.explore_rounded, label: isAr ? 'القبلة' : 'Qibla', onTap: () => _go(context, AppRoutes.qibla)),
                  _DrawerItem(icon: Icons.menu_book_rounded, label: isAr ? 'الأدعية والأذكار' : 'Duas & Dhikr', onTap: () => _go(context, AppRoutes.duas)),
                  _DrawerItem(icon: Icons.access_time_rounded, label: isAr ? 'أوقات الصلاة' : 'Prayer Times', onTap: () => _go(context, AppRoutes.prayers)),
                  _DrawerItem(icon: Icons.bookmark_rounded, label: isAr ? 'الرحلات المحفوظة' : 'Saved Trips', onTap: () => _go(context, AppRoutes.trips)),
                  _DrawerItem(
                    icon: Icons.shield_rounded,
                    label: isAr ? 'وضع القيادة الآمن' : 'Safety Mode',
                    onTap: () => _go(context, AppRoutes.safetyMode),
                    color: AppColors.warning,
                  ),
                  const _DrawerDivider(),
                  // Theme toggle
                  SwitchListTile(
                    secondary: Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                      child: Icon(isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded, color: AppColors.primary, size: 20),
                    ),
                    title: Text(isAr ? 'الوضع الليلي' : 'Dark Mode', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    value: isDark,
                    activeColor: AppColors.primary,
                    onChanged: (_) => ref.read(settingsProvider.notifier).toggleTheme(),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                  ),
                  // Language toggle
                  ListTile(
                    leading: Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(color: AppColors.info.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.translate_rounded, color: AppColors.info, size: 20),
                    ),
                    title: Text(isAr ? 'اللغة' : 'Language', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: AppColors.primaryContainer, borderRadius: BorderRadius.circular(12)),
                      child: Text(isAr ? '🇸🇦 عربي' : '🇺🇸 English',
                          style: const TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.w600, fontSize: 12)),
                    ),
                    onTap: () => ref.read(settingsProvider.notifier).setLanguage(isAr ? 'en' : 'ar'),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                  ),
                  const _DrawerDivider(),
                  _DrawerItem(icon: Icons.settings_rounded, label: isAr ? 'الإعدادات' : 'Settings', onTap: () => _go(context, AppRoutes.settings)),
                  _DrawerItem(icon: Icons.contact_support_rounded, label: isAr ? 'التواصل مع المطور' : 'Contact Developer', onTap: () => _go(context, AppRoutes.developerContact)),
                  _DrawerItem(icon: Icons.info_outline_rounded, label: isAr ? 'حول التطبيق' : 'About', onTap: () => _go(context, AppRoutes.about)),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            _DrawerFooter(isAr: isAr, isOnline: connectivity.isConnected, appVersion: AppConstants.appVersion),
          ],
        ),
      ),
    );
  }

  void _go(BuildContext ctx, String route) {
    Navigator.pop(ctx);
    ctx.go(route);
  }
}

class _DrawerHeader extends StatelessWidget {
  final AuthState auth; final bool isAr, isDark, isOnline;
  const _DrawerHeader({required this.auth, required this.isAr, required this.isDark, required this.isOnline});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 16, 16, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [AppColors.primaryDark, AppColors.primary],
        ),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 62, height: 62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.2),
              border: Border.all(color: Colors.white.withOpacity(0.4), width: 2),
            ),
            child: auth.isLoggedIn && auth.user?.photoUrl != null
                ? ClipOval(child: Image.network(auth.user!.photoUrl!, fit: BoxFit.cover))
                : const Icon(Icons.person_rounded, color: Colors.white, size: 34),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              auth.isLoggedIn ? (auth.user?.displayName ?? '') : (isAr ? 'المتابعة كضيف' : 'Guest'),
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
            ),
            if (auth.isLoggedIn) Text(auth.user?.email ?? '',
                style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 12)),
          ])),
          // Online indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: (isOnline ? AppColors.success : AppColors.error).withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: (isOnline ? AppColors.success : AppColors.error).withOpacity(0.4)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 6, height: 6, decoration: BoxDecoration(shape: BoxShape.circle, color: isOnline ? AppColors.success : AppColors.error)),
              const SizedBox(width: 4),
              Text(isAr ? (isOnline ? 'متصل' : 'غير متصل') : (isOnline ? 'Online' : 'Offline'),
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: isOnline ? AppColors.success : AppColors.error)),
            ]),
          ),
        ]),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.12), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withOpacity(0.2))),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.explore_outlined, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Text(isAr ? 'رحلة آمنة' : 'Safe Journey',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
          ]),
        ),
      ]),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon; final String label; final VoidCallback onTap;
  final bool highlight; final Color? color;
  const _DrawerItem({required this.icon, required this.label, required this.onTap, this.highlight = false, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
      child: ListTile(
        leading: Container(
          width: 36, height: 36,
          decoration: BoxDecoration(color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: c, size: 20),
        ),
        title: Text(label, style: TextStyle(fontSize: 14, fontWeight: highlight ? FontWeight.w700 : FontWeight.w500, color: color)),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      ),
    );
  }
}

class _DrawerDivider extends StatelessWidget {
  const _DrawerDivider();
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: Divider(height: 1),
  );
}

class _DrawerFooter extends StatelessWidget {
  final bool isAr, isOnline; final String appVersion;
  const _DrawerFooter({required this.isAr, required this.isOnline, required this.appVersion});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
    ),
    child: Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('v$appVersion', style: Theme.of(context).textTheme.bodySmall),
        Text(isAr ? AppConstants.developerName : AppConstants.developerNameEn,
            style: Theme.of(context).textTheme.bodySmall),
      ]),
      const SizedBox(height: 3),
      Text(
        '${isAr ? 'آخر تحديث' : 'Updated'}: ${isAr ? AppConstants.lastUpdate : AppConstants.lastUpdateEn}',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ]),
  );
}
