import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/providers/settings_provider.dart';
import '../../core/constants/app_constants.dart';

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAr = ref.watch(settingsProvider).locale.languageCode == 'ar';
    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(isAr ? 'حول التطبيق' : 'About'),
          leading: BackButton(onPressed: () => Navigator.pop(context)),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _AppHero(isAr: isAr),
            const SizedBox(height: 20),
            _InfoCard(
              icon: Icons.info_outline_rounded, color: AppColors.info,
              title: isAr ? 'عن التطبيق' : 'About the App',
              child: Text(
                isAr
                    ? 'رحلة آمنة هو تطبيقك المثالي للسفر الروحاني والآمن. يجمع بين أحدث تقنيات الملاحة والخرائط مع المحتوى الإسلامي الأصيل من أدعية وأوقات صلاة وبوصلة القبلة.'
                    : 'Safe Journey is your perfect companion for safe and spiritual travel. It combines navigation technology with authentic Islamic content including duas, prayer times, and Qibla compass.',
                style: const TextStyle(fontSize: 14, height: 1.75),
              ),
            ),
            const SizedBox(height: 16),
            _FeaturesCard(isAr: isAr),
            const SizedBox(height: 16),
            _InfoCard(
              icon: Icons.person_rounded, color: AppColors.secondary,
              title: isAr ? 'المطور' : 'Developer',
              child: Column(children: [
                _DevRow(isAr ? 'الاسم' : 'Name', isAr ? AppConstants.developerName : AppConstants.developerNameEn, Icons.badge_rounded, AppColors.primary),
                const SizedBox(height: 10),
                _DevRow(isAr ? 'البريد' : 'Email', AppConstants.developerEmail, Icons.email_rounded, AppColors.info),
                const SizedBox(height: 10),
                _DevRow('WhatsApp', '+${AppConstants.developerWhatsApp}', Icons.chat_rounded, const Color(0xFF25D366)),
                const SizedBox(height: 10),
                _DevRow('Telegram', '@${AppConstants.developerTelegram}', Icons.send_rounded, const Color(0xFF2CA5E0)),
              ]),
            ),
            const SizedBox(height: 16),
            _UpdateHistory(isAr: isAr),
            const SizedBox(height: 16),
            _StoreLinks(isAr: isAr),
            const SizedBox(height: 20),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              TextButton(
                onPressed: () async {
                  final uri = Uri.parse(AppConstants.privacyPolicyUrl);
                  if (await canLaunchUrl(uri)) launchUrl(uri);
                },
                child: Text(isAr ? 'سياسة الخصوصية' : 'Privacy Policy', style: const TextStyle(color: AppColors.primary)),
              ),
              const Text(' • ', style: TextStyle(color: AppColors.onSurfaceVariant)),
              TextButton(onPressed: () {}, child: Text(isAr ? 'شروط الاستخدام' : 'Terms', style: const TextStyle(color: AppColors.primary))),
            ]),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _AppHero extends StatelessWidget {
  final bool isAr;
  const _AppHero({required this.isAr});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(28),
    decoration: BoxDecoration(
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [AppColors.primaryDark, AppColors.primary, Color(0xFF3DAD82)]),
      borderRadius: BorderRadius.circular(24),
      boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))],
    ),
    child: Column(children: [
      Container(
        width: 90, height: 90,
        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.2),
            border: Border.all(color: Colors.white.withOpacity(0.4), width: 2)),
        child: const Icon(Icons.explore_rounded, color: Colors.white, size: 48),
      ),
      const SizedBox(height: 14),
      const Text('رحلة آمنة', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700)),
      const Text('Safe Journey', style: TextStyle(color: Colors.white70, fontSize: 16)),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
        child: Text('v${AppConstants.appVersion}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
      ),
    ]),
  );
}

class _FeaturesCard extends StatelessWidget {
  final bool isAr;
  const _FeaturesCard({required this.isAr});

  @override
  Widget build(BuildContext context) {
    final features = isAr ? [
      (Icons.map_rounded, 'خرائط وملاحة مع مقارنة الطرق'),
      (Icons.explore_rounded, 'بوصلة القبلة بحساب فلكي دقيق'),
      (Icons.access_time_rounded, 'أوقات الصلاة حسب GPS'),
      (Icons.menu_book_rounded, 'أدعية السفر مع تشغيل صوتي'),
      (Icons.shield_rounded, 'وضع القيادة الآمن'),
      (Icons.wifi_off_rounded, 'دعم كامل بدون إنترنت'),
    ] : [
      (Icons.map_rounded, 'Maps & navigation with route comparison'),
      (Icons.explore_rounded, 'Astronomical Qibla compass'),
      (Icons.access_time_rounded, 'GPS-based prayer times'),
      (Icons.menu_book_rounded, 'Travel duas with audio'),
      (Icons.shield_rounded, 'Safe driving mode'),
      (Icons.wifi_off_rounded, 'Full offline support'),
    ];
    return _InfoCard(
      icon: Icons.star_rounded, color: AppColors.warning,
      title: isAr ? 'المميزات' : 'Features',
      child: Column(
        children: features.map((f) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Icon(f.$1, color: AppColors.primary, size: 17),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(f.$2, style: const TextStyle(fontSize: 13))),
          ]),
        )).toList(),
      ),
    );
  }
}

Widget _DevRow(String label, String value, IconData icon, Color color) {
  return Row(children: [
    Icon(icon, color: color, size: 18),
    const SizedBox(width: 10),
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 10, color: AppColors.onSurfaceVariant)),
      Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
    ]),
  ]);
}

class _UpdateHistory extends StatelessWidget {
  final bool isAr;
  const _UpdateHistory({required this.isAr});

  @override
  Widget build(BuildContext context) {
    final items = isAr
        ? ['إطلاق التطبيق الأول', 'نظام الخرائط والملاحة مع مقارنة 4 طرق', 'بوصلة القبلة بحساب فلكي', 'أدعية السفر مع التشغيل الصوتي', 'أوقات الصلاة حسب الموقع']
        : ['Initial app launch', 'Maps with 4-route comparison system', 'Astronomical Qibla compass', 'Travel duas with audio', 'GPS-based prayer times'];
    return _InfoCard(
      icon: Icons.history_rounded, color: AppColors.primary,
      title: isAr ? 'سجل التحديثات' : 'Update History',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
            child: const Text('v1.0.0', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
          ),
          const SizedBox(width: 8),
          Text(isAr ? AppConstants.lastUpdate : AppConstants.lastUpdateEn,
              style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
        ]),
        const SizedBox(height: 10),
        ...items.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('• ', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 16)),
            Expanded(child: Text(item, style: const TextStyle(fontSize: 13))),
          ]),
        )),
      ]),
    );
  }
}

class _StoreLinks extends StatelessWidget {
  final bool isAr;
  const _StoreLinks({required this.isAr});

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) => _InfoCard(
    icon: Icons.link_rounded, color: AppColors.info,
    title: isAr ? 'روابط المتجر' : 'Store Links',
    child: Row(children: [
      Expanded(child: GestureDetector(
        onTap: () => _launch(AppConstants.playStoreUrl),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(color: const Color(0xFF01875F).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF01875F).withOpacity(0.3))),
          child: const Column(children: [
            Icon(Icons.android_rounded, color: Color(0xFF01875F), size: 28),
            SizedBox(height: 4),
            Text('Google Play', style: TextStyle(color: Color(0xFF01875F), fontWeight: FontWeight.w600, fontSize: 12)),
          ]),
        ),
      )),
      const SizedBox(width: 10),
      Expanded(child: GestureDetector(
        onTap: () => _launch(AppConstants.appStoreUrl),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(color: const Color(0xFF333333).withOpacity(0.08),
              borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF333333).withOpacity(0.2))),
          child: const Column(children: [
            Icon(Icons.apple_rounded, color: Color(0xFF333333), size: 28),
            SizedBox(height: 4),
            Text('App Store', style: TextStyle(color: Color(0xFF333333), fontWeight: FontWeight.w600, fontSize: 12)),
          ]),
        ),
      )),
    ]),
  );
}

class _InfoCard extends StatelessWidget {
  final IconData icon; final Color color; final String title; final Widget child;
  const _InfoCard({required this.icon, required this.color, required this.title, required this.child});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Theme.of(context).cardTheme.color,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12)],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 10),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
      ]),
      const SizedBox(height: 16),
      child,
    ]),
  );
}
