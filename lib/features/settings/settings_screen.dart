import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/providers/settings_provider.dart';
import '../../shared/providers/auth_provider.dart';
import '../../core/constants/app_constants.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final auth = ref.watch(authProvider);
    final isAr = settings.locale.languageCode == 'ar';
    final isDark = settings.themeMode == ThemeMode.dark;

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(isAr ? 'الإعدادات' : 'Settings'),
          leading: BackButton(onPressed: () => Navigator.pop(context)),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Profile section
            _ProfileCard(auth: auth, isAr: isAr),
            const SizedBox(height: 20),
            _SettingsSection(
              title: isAr ? 'المظهر' : 'Appearance',
              children: [
                _ToggleTile(
                  icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  title: isAr ? 'الوضع الليلي' : 'Dark Mode',
                  value: isDark,
                  color: AppColors.primary,
                  onChanged: (_) =>
                      ref.read(settingsProvider.notifier).toggleTheme(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SettingsSection(
              title: isAr ? 'اللغة' : 'Language',
              children: [
                _RadioTile(
                  icon: Icons.language_rounded,
                  title: 'العربية',
                  subtitle: 'Arabic',
                  selected: isAr,
                  color: AppColors.primary,
                  onTap: () =>
                      ref.read(settingsProvider.notifier).setLanguage('ar'),
                ),
                _RadioTile(
                  icon: Icons.language_rounded,
                  title: 'English',
                  subtitle: 'الإنجليزية',
                  selected: !isAr,
                  color: AppColors.primary,
                  onTap: () =>
                      ref.read(settingsProvider.notifier).setLanguage('en'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SettingsSection(
              title: isAr ? 'الإشعارات' : 'Notifications',
              children: [
                _ToggleTile(
                  icon: Icons.notifications_rounded,
                  title: isAr ? 'إشعارات الصلاة' : 'Prayer Notifications',
                  value: true,
                  color: AppColors.asrColor,
                  onChanged: (_) {},
                ),
                _ToggleTile(
                  icon: Icons.route_rounded,
                  title: isAr ? 'تنبيهات السفر' : 'Travel Alerts',
                  value: true,
                  color: AppColors.info,
                  onChanged: (_) {},
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SettingsSection(
              title: isAr ? 'الحساب' : 'Account',
              children: [
                if (auth.isLoggedIn)
                  _ActionTile(
                    icon: Icons.logout_rounded,
                    title: isAr ? 'تسجيل الخروج' : 'Sign Out',
                    color: AppColors.error,
                    onTap: () =>
                        ref.read(authProvider.notifier).signOut(),
                  )
                else
                  _ActionTile(
                    icon: Icons.login_rounded,
                    title: isAr ? 'تسجيل الدخول' : 'Sign In',
                    color: AppColors.primary,
                    onTap: () {},
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                '${isAr ? 'الإصدار' : 'Version'} ${AppConstants.appVersion}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final AuthState auth;
  final bool isAr;

  const _ProfileCard({required this.auth, required this.isAr});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.2),
              border: Border.all(color: Colors.white30, width: 2),
            ),
            child: const Icon(Icons.person_rounded,
                color: Colors.white, size: 32),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                auth.isLoggedIn
                    ? (auth.user?.displayName ?? '')
                    : (isAr ? 'المتابعة كضيف' : 'Guest User'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                auth.isLoggedIn
                    ? (auth.user?.email ?? '')
                    : (isAr ? 'التسجيل للمزامنة' : 'Sign in to sync'),
                style: TextStyle(
                    color: Colors.white.withOpacity(0.75), fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8, right: 4, left: 4),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
              ),
            ],
          ),
          child: Column(
            children: children
                .asMap()
                .entries
                .map((e) => Column(
                      children: [
                        e.value,
                        if (e.key < children.length - 1)
                          const Divider(height: 1, indent: 60),
                      ],
                    ))
                .toList(),
          ),
        ),
      ],
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final Color color;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      secondary: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontSize: 14)),
      value: value,
      activeColor: color,
      onChanged: onChanged,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}

class _RadioTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _RadioTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontSize: 14)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: selected
          ? const Icon(Icons.check_circle_rounded, color: AppColors.primary)
          : const Icon(Icons.circle_outlined, color: AppColors.onSurfaceVariant),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(title,
          style: TextStyle(
              fontSize: 14, fontWeight: FontWeight.w600, color: color)),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}
