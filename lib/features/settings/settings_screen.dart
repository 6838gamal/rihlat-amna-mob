import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/providers/settings_provider.dart';
import '../../shared/providers/auth_provider.dart';
import '../../core/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _notifyPrayer = true;
  bool _notifyTravel = true;
  bool _voiceEnabled = true;
  bool _safetyMode = false;

  @override
  Widget build(BuildContext context) {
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
            _ProfileCard(auth: auth, isAr: isAr),
            const SizedBox(height: 20),
            _SettingsGroup(
              title: isAr ? 'المظهر' : 'Appearance',
              children: [
                _SwitchTile(
                  icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  title: isAr ? 'الوضع الليلي' : 'Dark Mode',
                  subtitle: isAr ? 'تغيير مظهر التطبيق' : 'Change app appearance',
                  value: isDark, color: AppColors.primary,
                  onChanged: (_) => ref.read(settingsProvider.notifier).toggleTheme(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SettingsGroup(
              title: isAr ? 'اللغة' : 'Language',
              children: [
                _SelectionTile(
                  icon: Icons.language_rounded,
                  title: 'العربية', subtitle: 'Arabic • RTL',
                  selected: isAr, color: AppColors.primary,
                  onTap: () => ref.read(settingsProvider.notifier).setLanguage('ar'),
                ),
                const Divider(height: 1, indent: 60),
                _SelectionTile(
                  icon: Icons.translate_rounded,
                  title: 'English', subtitle: 'English • LTR',
                  selected: !isAr, color: AppColors.primary,
                  onTap: () => ref.read(settingsProvider.notifier).setLanguage('en'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SettingsGroup(
              title: isAr ? 'الصوت والتنبيهات' : 'Sound & Notifications',
              children: [
                _SwitchTile(
                  icon: Icons.volume_up_rounded,
                  title: isAr ? 'تفعيل الصوت' : 'Enable Voice',
                  subtitle: isAr ? 'قراءة الأدعية والتوجيهات' : 'Read duas and directions',
                  value: _voiceEnabled, color: AppColors.info,
                  onChanged: (v) => setState(() => _voiceEnabled = v),
                ),
                const Divider(height: 1, indent: 60),
                _SwitchTile(
                  icon: Icons.notifications_rounded,
                  title: isAr ? 'إشعارات الصلاة' : 'Prayer Notifications',
                  subtitle: isAr ? 'تنبيه قبل كل صلاة' : 'Alert before each prayer',
                  value: _notifyPrayer, color: AppColors.asrColor,
                  onChanged: (v) => setState(() => _notifyPrayer = v),
                ),
                const Divider(height: 1, indent: 60),
                _SwitchTile(
                  icon: Icons.route_rounded,
                  title: isAr ? 'تنبيهات السفر' : 'Travel Alerts',
                  subtitle: isAr ? 'تنبيهات الطريق والازدحام' : 'Road and traffic alerts',
                  value: _notifyTravel, color: AppColors.warning,
                  onChanged: (v) => setState(() => _notifyTravel = v),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SettingsGroup(
              title: isAr ? 'القيادة' : 'Driving',
              children: [
                _SwitchTile(
                  icon: Icons.shield_rounded,
                  title: isAr ? 'تفعيل وضع القيادة تلقائياً' : 'Auto Safety Mode',
                  subtitle: isAr ? 'تفعيل عند اكتشاف القيادة' : 'Enable when driving detected',
                  value: _safetyMode, color: AppColors.secondary,
                  onChanged: (v) => setState(() => _safetyMode = v),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SettingsGroup(
              title: isAr ? 'الحساب' : 'Account',
              children: [
                if (auth.isLoggedIn) ...[
                  _InfoTile(
                    icon: Icons.person_rounded,
                    title: auth.user?.displayName ?? '',
                    subtitle: auth.user?.email ?? '',
                    color: AppColors.primary,
                  ),
                  const Divider(height: 1, indent: 60),
                  _ActionTile(
                    icon: Icons.logout_rounded,
                    title: isAr ? 'تسجيل الخروج' : 'Sign Out',
                    color: AppColors.error,
                    onTap: () => _confirmSignOut(context, ref, isAr),
                  ),
                ] else
                  _ActionTile(
                    icon: Icons.login_rounded,
                    title: isAr ? 'تسجيل الدخول عبر Google' : 'Sign in with Google',
                    color: AppColors.primary,
                    onTap: () {
                      ref.read(authProvider.notifier).continueAsGuest();
                    },
                  ),
              ],
            ),
            const SizedBox(height: 12),
            _SettingsGroup(
              title: isAr ? 'المتقدم' : 'Advanced',
              children: [
                _ActionTile(
                  icon: Icons.restore_rounded,
                  title: isAr ? 'إعادة ضبط الإعدادات' : 'Reset Preferences',
                  color: AppColors.warning,
                  onTap: () => _confirmReset(context, isAr),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Center(
              child: Column(children: [
                Text('رحلة آمنة | Safe Journey', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('${isAr ? 'الإصدار' : 'Version'} ${AppConstants.appVersion}', style: Theme.of(context).textTheme.bodySmall),
                Text(isAr ? AppConstants.developerName : AppConstants.developerNameEn, style: Theme.of(context).textTheme.bodySmall),
              ]),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _confirmSignOut(BuildContext ctx, WidgetRef ref, bool isAr) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: Text(isAr ? 'تسجيل الخروج' : 'Sign Out'),
        content: Text(isAr ? 'هل أنت متأكد من تسجيل الخروج؟' : 'Are you sure you want to sign out?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(isAr ? 'إلغاء' : 'Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () { Navigator.pop(ctx); ref.read(authProvider.notifier).signOut(); },
            child: Text(isAr ? 'خروج' : 'Sign Out'),
          ),
        ],
      ),
    );
  }

  void _confirmReset(BuildContext ctx, bool isAr) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: Text(isAr ? 'إعادة الضبط' : 'Reset'),
        content: Text(isAr ? 'سيتم إعادة ضبط جميع الإعدادات إلى الافتراضية.' : 'All preferences will be reset to defaults.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(isAr ? 'إلغاء' : 'Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.warning),
            onPressed: () async {
              Navigator.pop(ctx);
              final p = await SharedPreferences.getInstance();
              await p.clear();
              if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(
                SnackBar(content: Text(isAr ? 'تم إعادة الضبط' : 'Reset complete'), backgroundColor: AppColors.success),
              );
            },
            child: Text(isAr ? 'إعادة الضبط' : 'Reset'),
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final AuthState auth; final bool isAr;
  const _ProfileCard({required this.auth, required this.isAr});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [AppColors.primaryDark, AppColors.primary]),
      borderRadius: BorderRadius.circular(20),
      boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 6))],
    ),
    child: Row(children: [
      Container(
        width: 60, height: 60,
        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.2), border: Border.all(color: Colors.white30, width: 2)),
        child: const Icon(Icons.person_rounded, color: Colors.white, size: 32),
      ),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          auth.isLoggedIn ? (auth.user?.displayName ?? '') : (isAr ? 'ضيف' : 'Guest'),
          style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 3),
        Text(
          auth.isLoggedIn ? (auth.user?.email ?? '') : (isAr ? 'سجّل الدخول للمزامنة' : 'Sign in to sync'),
          style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 13),
        ),
      ])),
    ]),
  );
}

class _SettingsGroup extends StatelessWidget {
  final String title; final List<Widget> children;
  const _SettingsGroup({required this.title, required this.children});

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Padding(
      padding: const EdgeInsets.only(bottom: 8, right: 4, left: 4),
      child: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary, letterSpacing: 0.3)),
    ),
    Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
      ),
      child: Column(children: children),
    ),
  ]);
}

class _SwitchTile extends StatelessWidget {
  final IconData icon; final String title; final String? subtitle;
  final bool value; final Color color; final ValueChanged<bool> onChanged;
  const _SwitchTile({required this.icon, required this.title, this.subtitle, required this.value, required this.color, required this.onChanged});

  @override
  Widget build(BuildContext context) => SwitchListTile(
    secondary: Container(
      width: 36, height: 36,
      decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
      child: Icon(icon, color: color, size: 20),
    ),
    title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
    subtitle: subtitle != null ? Text(subtitle!, style: const TextStyle(fontSize: 11, color: AppColors.onSurfaceVariant)) : null,
    value: value, activeColor: color, onChanged: onChanged,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
  );
}

class _SelectionTile extends StatelessWidget {
  final IconData icon; final String title; final String? subtitle;
  final bool selected; final Color color; final VoidCallback onTap;
  const _SelectionTile({required this.icon, required this.title, this.subtitle, required this.selected, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Container(
      width: 36, height: 36,
      decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
      child: Icon(icon, color: color, size: 20),
    ),
    title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
    subtitle: subtitle != null ? Text(subtitle!, style: const TextStyle(fontSize: 11)) : null,
    trailing: Icon(
      selected ? Icons.check_circle_rounded : Icons.circle_outlined,
      color: selected ? color : AppColors.onSurfaceVariant,
    ),
    onTap: onTap,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
  );
}

class _InfoTile extends StatelessWidget {
  final IconData icon; final String title; final String? subtitle; final Color color;
  const _InfoTile({required this.icon, required this.title, this.subtitle, required this.color});

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Container(
      width: 36, height: 36,
      decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
      child: Icon(icon, color: color, size: 20),
    ),
    title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
    subtitle: subtitle != null ? Text(subtitle!, style: const TextStyle(fontSize: 12)) : null,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
  );
}

class _ActionTile extends StatelessWidget {
  final IconData icon; final String title; final Color color; final VoidCallback onTap;
  const _ActionTile({required this.icon, required this.title, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Container(
      width: 36, height: 36,
      decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
      child: Icon(icon, color: color, size: 20),
    ),
    title: Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
    onTap: onTap,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
  );
}
