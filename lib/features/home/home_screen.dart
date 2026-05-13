import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../routes/app_router.dart';
import '../../shared/widgets/app_drawer.dart';
import '../../shared/providers/settings_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAr = ref.watch(settingsProvider).locale.languageCode == 'ar';
    final isDark = ref.watch(settingsProvider).themeMode == ThemeMode.dark;

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        drawer: const AppDrawer(),
        body: CustomScrollView(
          slivers: [
            _buildAppBar(context, isAr, isDark),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _MapPreviewCard(isAr: isAr),
                    const SizedBox(height: 20),
                    _QuickActionsRow(isAr: isAr),
                    const SizedBox(height: 20),
                    _PrayerTimesCard(isAr: isAr),
                    const SizedBox(height: 20),
                    _DuaTravelCard(isAr: isAr),
                    const SizedBox(height: 20),
                    _SectionTitle(isAr ? 'الخدمات السريعة' : 'Quick Services'),
                    const SizedBox(height: 12),
                    _ServicesGrid(isAr: isAr),
                    const SizedBox(height: 20),
                    _SectionTitle(isAr ? 'آخر الرحلات' : 'Recent Trips'),
                    const SizedBox(height: 12),
                    _RecentTrips(isAr: isAr),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.go(AppRoutes.maps),
          backgroundColor: AppColors.primary,
          icon: const Icon(Icons.navigation_rounded, color: Colors.white),
          label: Text(
            isAr ? 'بدء رحلة' : 'Start Trip',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }

  SliverAppBar _buildAppBar(BuildContext context, bool isAr, bool isDark) {
    return SliverAppBar(
      expandedHeight: 100,
      floating: true,
      pinned: true,
      elevation: 0,
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      leading: Builder(
        builder: (context) => IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_none_rounded),
          onPressed: () {},
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          isAr ? 'رحلة آمنة' : 'Safe Journey',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : AppColors.primaryDark,
          ),
        ),
        centerTitle: true,
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
    );
  }
}

class _MapPreviewCard extends StatelessWidget {
  final bool isAr;

  const _MapPreviewCard({required this.isAr});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [AppColors.primary.withOpacity(0.8), AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Grid pattern simulating a map
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: CustomPaint(painter: _MapPatternPainter()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on_rounded,
                        color: Colors.white, size: 20),
                    const SizedBox(width: 6),
                    Text(
                      isAr ? 'موقعي الحالي' : 'Current Location',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  isAr ? 'اضغط لبدء رحلة جديدة' : 'Tap to start a new trip',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: Colors.white.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.navigation_rounded,
                          color: Colors.white, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        isAr ? 'ابحث عن وجهتك' : 'Search destination',
                        style: const TextStyle(
                            color: Colors.white, fontSize: 13),
                      ),
                    ],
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

class _MapPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.06)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    for (var i = 0; i < 8; i++) {
      canvas.drawLine(
          Offset(size.width * i / 7, 0), Offset(size.width * i / 7, size.height), paint);
    }
    for (var i = 0; i < 6; i++) {
      canvas.drawLine(
          Offset(0, size.height * i / 5), Offset(size.width, size.height * i / 5), paint);
    }
  }

  @override
  bool shouldRepaint(_MapPatternPainter oldDelegate) => false;
}

class _QuickActionsRow extends StatelessWidget {
  final bool isAr;

  const _QuickActionsRow({required this.isAr});

  @override
  Widget build(BuildContext context) {
    final items = [
      _QuickAction(
          icon: Icons.explore_rounded,
          label: isAr ? 'القبلة' : 'Qibla',
          color: AppColors.primary,
          route: AppRoutes.qibla),
      _QuickAction(
          icon: Icons.access_time_rounded,
          label: isAr ? 'الصلاة' : 'Prayers',
          color: AppColors.asrColor,
          route: AppRoutes.prayers),
      _QuickAction(
          icon: Icons.menu_book_rounded,
          label: isAr ? 'الأدعية' : 'Duas',
          color: AppColors.secondary,
          route: AppRoutes.duas),
      _QuickAction(
          icon: Icons.shield_rounded,
          label: isAr ? 'آمن' : 'Safe',
          color: AppColors.warning,
          route: AppRoutes.safetyMode),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: items
          .map((item) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: _QuickActionButton(item: item),
                ),
              ))
          .toList(),
    );
  }
}

class _QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  final String route;

  const _QuickAction(
      {required this.icon,
      required this.label,
      required this.color,
      required this.route});
}

class _QuickActionButton extends StatelessWidget {
  final _QuickAction item;

  const _QuickActionButton({required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go(item.route),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: item.color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: item.color.withOpacity(0.2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(item.icon, color: item.color, size: 26),
            const SizedBox(height: 6),
            Text(
              item.label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: item.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrayerTimesCard extends StatelessWidget {
  final bool isAr;

  const _PrayerTimesCard({required this.isAr});

  @override
  Widget build(BuildContext context) {
    final prayers = [
      _PrayerItem(isAr ? 'الفجر' : 'Fajr', '05:12', AppColors.fajrColor),
      _PrayerItem(isAr ? 'الظهر' : 'Dhuhr', '12:15', AppColors.dhuhrColor),
      _PrayerItem(isAr ? 'العصر' : 'Asr', '15:45', AppColors.asrColor),
      _PrayerItem(isAr ? 'المغرب' : 'Maghrib', '18:30', AppColors.maghribColor),
      _PrayerItem(isAr ? 'العشاء' : 'Isha', '20:00', AppColors.ishaColor),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.access_time_rounded,
                  color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                isAr ? 'أوقات الصلاة' : 'Prayer Times',
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 16),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => context.go(AppRoutes.prayers),
                child: Text(isAr ? 'الكل' : 'All',
                    style: const TextStyle(fontSize: 13)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: prayers
                .map((p) => _PrayerChip(prayer: p))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _PrayerItem {
  final String name;
  final String time;
  final Color color;

  const _PrayerItem(this.name, this.time, this.color);
}

class _PrayerChip extends StatelessWidget {
  final _PrayerItem prayer;

  const _PrayerChip({required this.prayer});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: prayer.color.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Icon(Icons.wb_sunny_outlined,
                color: prayer.color, size: 18),
          ),
        ),
        const SizedBox(height: 4),
        Text(prayer.name,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
        Text(prayer.time,
            style: TextStyle(
                fontSize: 11,
                color: prayer.color,
                fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class _DuaTravelCard extends StatelessWidget {
  final bool isAr;

  const _DuaTravelCard({required this.isAr});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.secondary.withOpacity(0.15),
            AppColors.secondaryLight.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.secondary.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.menu_book_rounded,
                    color: AppColors.secondary, size: 20),
              ),
              const SizedBox(width: 10),
              Text(
                isAr ? 'دعاء السفر' : 'Travel Dua',
                style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppColors.secondary),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'اللَّهُمَّ إِنَّا نَسْأَلُكَ فِي سَفَرِنَا هَذَا الْبِرَّ وَالتَّقْوَى، وَمِنَ الْعَمَلِ مَا تَرْضَى',
            style: TextStyle(
              fontSize: 16,
              height: 1.8,
              color: AppColors.onSurface.withOpacity(0.85),
            ),
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _DuaButton(
                icon: Icons.volume_up_rounded,
                label: isAr ? 'استمع' : 'Listen',
                color: AppColors.secondary,
                onTap: () {},
              ),
              const SizedBox(width: 10),
              _DuaButton(
                icon: Icons.menu_book_rounded,
                label: isAr ? 'المزيد' : 'More',
                color: AppColors.primary,
                onTap: () => context.go(AppRoutes.duas),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DuaButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _DuaButton(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                  color: color, fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServicesGrid extends StatelessWidget {
  final bool isAr;

  const _ServicesGrid({required this.isAr});

  @override
  Widget build(BuildContext context) {
    final services = [
      _Service(Icons.map_rounded, isAr ? 'الخرائط' : 'Maps',
          AppColors.info, AppRoutes.maps),
      _Service(Icons.explore_rounded, isAr ? 'القبلة' : 'Qibla',
          AppColors.primary, AppRoutes.qibla),
      _Service(Icons.bookmark_rounded, isAr ? 'رحلاتي' : 'My Trips',
          AppColors.warning, AppRoutes.trips),
      _Service(Icons.shield_rounded, isAr ? 'وضع آمن' : 'Safe Mode',
          AppColors.error, AppRoutes.safetyMode),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.6,
      ),
      itemCount: services.length,
      itemBuilder: (context, i) => _ServiceCard(service: services[i]),
    );
  }
}

class _Service {
  final IconData icon;
  final String label;
  final Color color;
  final String route;

  const _Service(this.icon, this.label, this.color, this.route);
}

class _ServiceCard extends StatelessWidget {
  final _Service service;

  const _ServiceCard({required this.service});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go(service.route),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: service.color.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: service.color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(service.icon, color: service.color, size: 24),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                service.label,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentTrips extends StatelessWidget {
  final bool isAr;

  const _RecentTrips({required this.isAr});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(Icons.directions_car_outlined,
              color: AppColors.primary.withOpacity(0.4), size: 40),
          const SizedBox(height: 10),
          Text(
            isAr ? 'لا توجد رحلات محفوظة بعد' : 'No saved trips yet',
            style: TextStyle(
              color: AppColors.onSurface.withOpacity(0.5),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => context.go(AppRoutes.maps),
            child: Text(isAr ? 'ابدأ رحلتك الأولى' : 'Start your first trip'),
          ),
        ],
      ),
    );
  }
}
