import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../routes/app_router.dart';
import '../../shared/widgets/app_drawer.dart';
import '../../shared/providers/settings_provider.dart';
import '../../shared/providers/prayer_provider.dart';
import '../../shared/providers/connectivity_provider.dart';
import '../../shared/widgets/shimmer_loading.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAr = ref.watch(settingsProvider).locale.languageCode == 'ar';
    final isDark = ref.watch(settingsProvider).themeMode == ThemeMode.dark;
    final isOnline = ref.watch(connectivityProvider).isConnected;

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        drawer: const AppDrawer(),
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            _HomeAppBar(isAr: isAr, isDark: isDark, isOnline: isOnline),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!isOnline) _OfflineBanner(isAr: isAr),
                    const SizedBox(height: 4),
                    _GreetingCard(isAr: isAr),
                    const SizedBox(height: 16),
                    _MapPreviewCard(isAr: isAr),
                    const SizedBox(height: 16),
                    _QuickActionsRow(isAr: isAr),
                    const SizedBox(height: 20),
                    _PrayerTimesWidget(isAr: isAr),
                    const SizedBox(height: 16),
                    _DuaTravelCard(isAr: isAr),
                    const SizedBox(height: 20),
                    _SectionHeader(
                      title: isAr ? 'الخدمات السريعة' : 'Quick Services',
                      isAr: isAr,
                    ),
                    const SizedBox(height: 12),
                    _ServicesGrid(isAr: isAr),
                    const SizedBox(height: 20),
                    _SectionHeader(
                      title: isAr ? 'آخر الرحلات' : 'Recent Trips',
                      action: isAr ? 'الكل' : 'All',
                      onAction: () => context.go(AppRoutes.trips),
                      isAr: isAr,
                    ),
                    const SizedBox(height: 12),
                    _RecentTripsList(isAr: isAr),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ],
        ),
        floatingActionButton: _StartTripFAB(isAr: isAr),
      ),
    );
  }
}

class _HomeAppBar extends StatelessWidget {
  final bool isAr, isDark, isOnline;
  const _HomeAppBar({required this.isAr, required this.isDark, required this.isOnline});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 0,
      floating: true,
      snap: true,
      elevation: 0,
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      leading: Builder(
        builder: (ctx) => IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => Scaffold.of(ctx).openDrawer(),
        ),
      ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28, height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryLight]),
            ),
            child: const Icon(Icons.explore_rounded, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 8),
          Text(
            isAr ? 'رحلة آمنة' : 'Safe Journey',
            style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : AppColors.primaryDark,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: Icon(
            isOnline ? Icons.wifi_rounded : Icons.wifi_off_rounded,
            color: isOnline ? AppColors.success : AppColors.error,
            size: 20,
          ),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.notifications_none_rounded),
          onPressed: () {},
        ),
      ],
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  final bool isAr;
  const _OfflineBanner({required this.isAr});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off_rounded, color: AppColors.error, size: 18),
          const SizedBox(width: 8),
          Text(
            isAr ? 'أنت في وضع عدم الاتصال' : 'You are offline',
            style: const TextStyle(color: AppColors.error, fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _GreetingCard extends StatelessWidget {
  final bool isAr;
  const _GreetingCard({required this.isAr});

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return isAr ? 'صباح الخير 🌅' : 'Good Morning 🌅';
    if (h < 17) return isAr ? 'مساء النور 🌞' : 'Good Afternoon 🌞';
    return isAr ? 'مساء الخير 🌙' : 'Good Evening 🌙';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(_greeting, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primaryContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Icon(Icons.location_on_rounded, color: AppColors.primaryDark, size: 14),
              const SizedBox(width: 4),
              Text(
                isAr ? 'الرياض' : 'Riyadh',
                style: const TextStyle(color: AppColors.primaryDark, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MapPreviewCard extends StatelessWidget {
  final bool isAr;
  const _MapPreviewCard({required this.isAr});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go(AppRoutes.maps),
      child: Hero(
        tag: 'map_card',
        child: Container(
          height: 170,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primaryDark, AppColors.primary, Color(0xFF3DAD82)],
            ),
            boxShadow: [
              BoxShadow(color: AppColors.primary.withOpacity(0.35), blurRadius: 20, offset: const Offset(0, 8)),
            ],
          ),
          child: Stack(
            children: [
              Positioned.fill(child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: CustomPaint(painter: _MapGridPainter()),
              )),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                        child: Row(children: [
                          const Icon(Icons.location_on_rounded, color: Colors.white, size: 14),
                          const SizedBox(width: 4),
                          Text(isAr ? 'موقعك الحالي' : 'Your location', style: const TextStyle(color: Colors.white, fontSize: 12)),
                        ]),
                      ),
                    ]),
                    const Spacer(),
                    Text(
                      isAr ? 'ابدأ رحلتك الآن' : 'Start your journey now',
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Row(children: [
                      _MapChip(icon: Icons.navigation_rounded, label: isAr ? 'بدء رحلة' : 'Navigate'),
                      const SizedBox(width: 8),
                      _MapChip(icon: Icons.search_rounded, label: isAr ? 'بحث' : 'Search'),
                    ]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapChip extends StatelessWidget {
  final IconData icon; final String label;
  const _MapChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.2),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.white.withOpacity(0.35)),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: Colors.white, size: 14),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500)),
    ]),
  );
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.white.withOpacity(0.07)..strokeWidth = 1..style = PaintingStyle.stroke;
    for (var i = 0; i < 10; i++) canvas.drawLine(Offset(size.width * i / 9, 0), Offset(size.width * i / 9, size.height), p);
    for (var i = 0; i < 7; i++) canvas.drawLine(Offset(0, size.height * i / 6), Offset(size.width, size.height * i / 6), p);
  }
  @override bool shouldRepaint(_) => false;
}

class _QuickActionsRow extends StatelessWidget {
  final bool isAr;
  const _QuickActionsRow({required this.isAr});

  @override
  Widget build(BuildContext context) {
    final items = [
      _QA(Icons.explore_rounded, isAr ? 'القبلة' : 'Qibla', AppColors.primary, AppRoutes.qibla),
      _QA(Icons.access_time_rounded, isAr ? 'الصلاة' : 'Prayers', AppColors.asrColor, AppRoutes.prayers),
      _QA(Icons.menu_book_rounded, isAr ? 'الأدعية' : 'Duas', AppColors.secondary, AppRoutes.duas),
      _QA(Icons.shield_rounded, isAr ? 'آمن' : 'Safe', AppColors.warning, AppRoutes.safetyMode),
    ];
    return Row(
      children: items.map((item) => Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: GestureDetector(
            onTap: () => context.go(item.route),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: item.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: item.color.withOpacity(0.2)),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: item.color.withOpacity(0.15)),
                  child: Icon(item.icon, color: item.color, size: 22),
                ),
                const SizedBox(height: 6),
                Text(item.label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: item.color)),
              ]),
            ),
          ),
        ),
      )).toList(),
    );
  }
}

class _QA {
  final IconData icon; final String label; final Color color; final String route;
  const _QA(this.icon, this.label, this.color, this.route);
}

class _PrayerTimesWidget extends ConsumerWidget {
  final bool isAr;
  const _PrayerTimesWidget({required this.isAr});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prayer = ref.watch(prayerProvider);

    if (prayer.isLoading) return const ShimmerPrayerCard();

    final times = prayer.times;
    final remaining = times?.timeToNextPrayer;
    final h = remaining?.inHours ?? 0;
    final m = (remaining?.inMinutes ?? 0) % 60;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.06), blurRadius: 20, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.access_time_rounded, color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            Text(isAr ? 'أوقات الصلاة' : 'Prayer Times',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const Spacer(),
            if (times != null) Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: AppColors.primaryContainer, borderRadius: BorderRadius.circular(20)),
              child: Text(
                '${isAr ? times.nextPrayerName : times.nextPrayerNameEn} ${isAr ? 'بعد' : 'in'} ${h}:${m.toString().padLeft(2,'0')}',
                style: const TextStyle(color: AppColors.primaryDark, fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ),
            TextButton(onPressed: () => context.go(AppRoutes.prayers),
                child: Text(isAr ? 'الكل' : 'All', style: const TextStyle(fontSize: 12))),
          ]),
          const SizedBox(height: 14),
          if (times == null)
            const Center(child: Text('—'))
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: times.allPrayers.where((p) => p.nameAr != 'الشروق').map((p) => _PrayerChip(
                name: isAr ? p.nameAr : p.nameEn,
                time: p.formattedTime.split(' ')[0],
                amPm: p.formattedTime.split(' ')[1],
                isPassed: p.isPassed,
                color: _prayerColor(p.nameEn),
              )).toList(),
            ),
        ],
      ),
    );
  }

  Color _prayerColor(String name) {
    switch (name) {
      case 'Fajr': return AppColors.fajrColor;
      case 'Dhuhr': return AppColors.dhuhrColor;
      case 'Asr': return AppColors.asrColor;
      case 'Maghrib': return AppColors.maghribColor;
      case 'Isha': return AppColors.ishaColor;
      default: return AppColors.primary;
    }
  }
}

class _PrayerChip extends StatelessWidget {
  final String name, time, amPm;
  final bool isPassed;
  final Color color;
  const _PrayerChip({required this.name, required this.time, required this.amPm, required this.isPassed, required this.color});

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: isPassed ? 0.45 : 1.0,
    child: Column(children: [
      Container(
        width: 44, height: 44,
        decoration: BoxDecoration(color: color.withOpacity(0.15), shape: BoxShape.circle),
        child: Center(child: Text(time, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color))),
      ),
      const SizedBox(height: 4),
      Text(name, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
      Text(amPm, style: TextStyle(fontSize: 9, color: color)),
    ]),
  );
}

class _DuaTravelCard extends StatelessWidget {
  final bool isAr;
  const _DuaTravelCard({required this.isAr});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [AppColors.secondary.withOpacity(0.12), AppColors.secondaryLight.withOpacity(0.04)]),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.secondary.withOpacity(0.2)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: AppColors.secondary.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.menu_book_rounded, color: AppColors.secondary, size: 20),
          ),
          const SizedBox(width: 10),
          Text(isAr ? 'دعاء السفر' : 'Travel Dua',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.secondary)),
          const Spacer(),
          TextButton(onPressed: () => context.go(AppRoutes.duas),
              child: Text(isAr ? 'المزيد' : 'More', style: const TextStyle(fontSize: 12))),
        ]),
        const SizedBox(height: 12),
        Text(
          'اللَّهُمَّ إِنَّا نَسْأَلُكَ فِي سَفَرِنَا هَذَا الْبِرَّ وَالتَّقْوَى',
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 17, height: 1.9, fontWeight: FontWeight.w500, color: AppColors.primaryDark),
        ),
        const SizedBox(height: 12),
        Row(children: [
          _DuaChip(Icons.volume_up_rounded, isAr ? 'استمع' : 'Listen', AppColors.secondary, () {}),
          const SizedBox(width: 8),
          _DuaChip(Icons.copy_rounded, isAr ? 'نسخ' : 'Copy', AppColors.primary, () {}),
          const SizedBox(width: 8),
          _DuaChip(Icons.share_rounded, isAr ? 'مشاركة' : 'Share', AppColors.info, () {}),
        ]),
      ]),
    );
  }
}

class _DuaChip extends StatelessWidget {
  final IconData icon; final String label; final Color color; final VoidCallback onTap;
  const _DuaChip(this.icon, this.label, this.color, this.onTap);

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withOpacity(0.2))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: color, size: 14), const SizedBox(width: 5),
        Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
      ]),
    ),
  );
}

class _SectionHeader extends StatelessWidget {
  final String title; final String? action; final VoidCallback? onAction; final bool isAr;
  const _SectionHeader({required this.title, this.action, this.onAction, required this.isAr});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      if (action != null) TextButton(onPressed: onAction, child: Text(action!, style: const TextStyle(fontSize: 13))),
    ],
  );
}

class _ServicesGrid extends StatelessWidget {
  final bool isAr;
  const _ServicesGrid({required this.isAr});

  @override
  Widget build(BuildContext context) {
    final items = [
      _Svc(Icons.map_rounded, isAr ? 'الخرائط' : 'Maps', AppColors.info, AppRoutes.maps),
      _Svc(Icons.explore_rounded, isAr ? 'القبلة' : 'Qibla', AppColors.primary, AppRoutes.qibla),
      _Svc(Icons.bookmark_rounded, isAr ? 'رحلاتي' : 'My Trips', AppColors.warning, AppRoutes.trips),
      _Svc(Icons.shield_rounded, isAr ? 'وضع آمن' : 'Safe Mode', AppColors.error, AppRoutes.safetyMode),
    ];
    return GridView.builder(
      shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.7),
      itemCount: items.length,
      itemBuilder: (ctx, i) => GestureDetector(
        onTap: () => ctx.go(items[i].route),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(ctx).cardTheme.color,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: items[i].color.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 3))],
          ),
          child: Row(children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(color: items[i].color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
              child: Icon(items[i].icon, color: items[i].color, size: 24),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(items[i].label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14))),
            Icon(Icons.arrow_forward_ios_rounded, size: 12, color: items[i].color.withOpacity(0.5)),
          ]),
        ),
      ),
    );
  }
}

class _Svc { final IconData icon; final String label; final Color color; final String route;
  const _Svc(this.icon, this.label, this.color, this.route); }

class _RecentTripsList extends StatelessWidget {
  final bool isAr;
  const _RecentTripsList({required this.isAr});

  @override
  Widget build(BuildContext context) {
    final trips = [
      _Trip(isAr ? 'الرياض' : 'Riyadh', isAr ? 'جدة' : 'Jeddah', '950 km', isAr ? 'أمس' : 'Yesterday', AppColors.primary),
      _Trip(isAr ? 'جدة' : 'Jeddah', isAr ? 'مكة المكرمة' : 'Makkah', '80 km', isAr ? 'قبل يومين' : '2 days ago', AppColors.secondary),
    ];
    return Column(
      children: trips.map((t) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: t.color.withOpacity(0.06), blurRadius: 10)],
        ),
        child: Row(children: [
          Column(children: [
            Container(width: 10, height: 10, decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.primary)),
            Container(width: 2, height: 20, color: t.color.withOpacity(0.3)),
            Container(width: 10, height: 10, decoration: BoxDecoration(shape: BoxShape.circle, color: t.color)),
          ]),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.from, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 10),
            Text(t.to, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: t.color)),
          ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(t.dist, style: TextStyle(fontWeight: FontWeight.w700, color: t.color, fontSize: 14)),
            Text(t.date, style: const TextStyle(fontSize: 11, color: AppColors.onSurfaceVariant)),
          ]),
          const SizedBox(width: 8),
          IconButton(icon: Icon(Icons.replay_rounded, color: t.color, size: 20), onPressed: () => context.go(AppRoutes.maps)),
        ]),
      )).toList(),
    );
  }
}

class _Trip { final String from, to, dist, date; final Color color;
  const _Trip(this.from, this.to, this.dist, this.date, this.color); }

class _StartTripFAB extends StatelessWidget {
  final bool isAr;
  const _StartTripFAB({required this.isAr});

  @override
  Widget build(BuildContext context) => FloatingActionButton.extended(
    onPressed: () => context.go(AppRoutes.maps),
    backgroundColor: AppColors.primary,
    elevation: 4,
    icon: const Icon(Icons.navigation_rounded, color: Colors.white),
    label: Text(isAr ? 'بدء رحلة' : 'Start Trip',
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
  );
}
