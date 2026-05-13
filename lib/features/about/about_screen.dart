import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
            // App header
            _AppHeader(isAr: isAr),
            const SizedBox(height: 20),
            // Description
            _InfoCard(
              title: isAr ? 'عن التطبيق' : 'About the App',
              content: isAr
                  ? 'رحلة آمنة هو تطبيق ذكي للمسافر العربي والمسلم، يجمع بين الخرائط والملاحة والأدعية الإسلامية والقبلة وأوقات الصلاة في تجربة متكاملة وآمنة.'
                  : 'Safe Journey is a smart app for Arab and Muslim travelers, combining maps, navigation, Islamic duas, Qibla direction, and prayer times in a complete and safe experience.',
            ),
            const SizedBox(height: 12),
            // Features
            _FeaturesList(isAr: isAr),
            const SizedBox(height: 12),
            // Update history
            _UpdateHistory(isAr: isAr),
            const SizedBox(height: 12),
            // Actions
            _ActionButtons(isAr: isAr),
            const SizedBox(height: 20),
            // Developer
            _DeveloperCard(isAr: isAr),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

class _AppHeader extends StatelessWidget {
  final bool isAr;

  const _AppHeader({required this.isAr});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryDark, AppColors.primary, AppColors.primaryLight],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: AppColors.primary.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.2),
            ),
            child: const Icon(Icons.explore_rounded,
                color: Colors.white, size: 50),
          ),
          const SizedBox(height: 16),
          const Text(
            'رحلة آمنة',
            style: TextStyle(
                color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700),
          ),
          Text(
            'Safe Journey',
            style: TextStyle(
                color: Colors.white.withOpacity(0.75), fontSize: 16),
          ),
          const SizedBox(height: 12),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${isAr ? 'الإصدار' : 'Version'} ${AppConstants.appVersion}',
              style:
                  const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String content;

  const _InfoCard({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 10),
          Text(content,
              style: const TextStyle(
                  fontSize: 14, height: 1.7, color: AppColors.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _FeaturesList extends StatelessWidget {
  final bool isAr;

  const _FeaturesList({required this.isAr});

  @override
  Widget build(BuildContext context) {
    final features = [
      _Feature(Icons.map_rounded, isAr ? 'الخرائط والملاحة' : 'Maps & Navigation', AppColors.info),
      _Feature(Icons.explore_rounded, isAr ? 'اتجاه القبلة' : 'Qibla Direction', AppColors.primary),
      _Feature(Icons.access_time_rounded, isAr ? 'أوقات الصلاة' : 'Prayer Times', AppColors.asrColor),
      _Feature(Icons.menu_book_rounded, isAr ? 'الأدعية والأذكار' : 'Duas & Dhikr', AppColors.secondary),
      _Feature(Icons.shield_rounded, isAr ? 'وضع القيادة الآمن' : 'Safety Driving Mode', AppColors.warning),
      _Feature(Icons.wifi_off_rounded, isAr ? 'دعم بدون إنترنت' : 'Offline Support', AppColors.success),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isAr ? 'المميزات' : 'Features',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          const SizedBox(height: 14),
          ...features.map((f) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: f.color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(f.icon, color: f.color, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Text(f.label,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w500)),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

class _Feature {
  final IconData icon;
  final String label;
  final Color color;

  const _Feature(this.icon, this.label, this.color);
}

class _UpdateHistory extends StatelessWidget {
  final bool isAr;

  const _UpdateHistory({required this.isAr});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isAr ? 'سجل التحديثات' : 'Update History',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          const SizedBox(height: 14),
          _UpdateEntry(
            version: '1.0.0',
            date: 'May 2026',
            changes: isAr
                ? ['إطلاق التطبيق الأولي', 'الخرائط والملاحة', 'القبلة وأوقات الصلاة', 'الأدعية والأذكار', 'وضع القيادة الآمن']
                : ['Initial app launch', 'Maps & Navigation', 'Qibla & Prayer Times', 'Duas & Dhikr', 'Safety Driving Mode'],
          ),
        ],
      ),
    );
  }
}

class _UpdateEntry extends StatelessWidget {
  final String version;
  final String date;
  final List<String> changes;

  const _UpdateEntry(
      {required this.version, required this.date, required this.changes});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'v$version',
                style: const TextStyle(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w700,
                    fontSize: 12),
              ),
            ),
            const SizedBox(width: 8),
            Text(date,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.onSurfaceVariant)),
          ],
        ),
        const SizedBox(height: 8),
        ...changes.map((c) => Padding(
              padding: const EdgeInsets.only(bottom: 4, right: 8, left: 8),
              child: Row(
                children: [
                  const Icon(Icons.check_rounded,
                      color: AppColors.success, size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                      child: Text(c, style: const TextStyle(fontSize: 13))),
                ],
              ),
            )),
      ],
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final bool isAr;

  const _ActionButtons({required this.isAr});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionBtn(
            icon: Icons.star_rounded,
            label: isAr ? 'تقييم التطبيق' : 'Rate App',
            color: AppColors.warning,
            onTap: () {},
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ActionBtn(
            icon: Icons.share_rounded,
            label: isAr ? 'مشاركة' : 'Share',
            color: AppColors.primary,
            onTap: () {},
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ActionBtn(
            icon: Icons.privacy_tip_rounded,
            label: isAr ? 'الخصوصية' : 'Privacy',
            color: AppColors.info,
            onTap: () {},
          ),
        ),
      ],
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 5),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: color, fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeveloperCard extends StatelessWidget {
  final bool isAr;

  const _DeveloperCard({required this.isAr});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04), blurRadius: 10),
        ],
      ),
      child: Column(
        children: [
          Text(
            isAr ? 'تم التطوير بواسطة' : 'Developed by',
            style: const TextStyle(
                fontSize: 13, color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 6),
          Text(
            AppConstants.developerName,
            style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: AppColors.primary),
          ),
          const SizedBox(height: 4),
          Text(
            '${isAr ? 'آخر تحديث' : 'Last Update'}: ${AppConstants.lastUpdate}',
            style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
