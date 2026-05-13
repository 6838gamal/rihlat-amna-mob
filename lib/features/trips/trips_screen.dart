import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/providers/settings_provider.dart';

class TripsScreen extends ConsumerWidget {
  const TripsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAr = ref.watch(settingsProvider).locale.languageCode == 'ar';

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(isAr ? 'رحلاتي' : 'My Trips'),
          leading: BackButton(onPressed: () => Navigator.pop(context)),
          actions: [
            IconButton(
              icon: const Icon(Icons.filter_list_rounded),
              onPressed: () {},
            ),
          ],
        ),
        body: Column(
          children: [
            _StatsRow(isAr: isAr),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _SectionLabel(isAr ? 'هذا الأسبوع' : 'This Week'),
                  const SizedBox(height: 8),
                  _TripCard(
                    from: isAr ? 'الرياض' : 'Riyadh',
                    to: isAr ? 'جدة' : 'Jeddah',
                    date: isAr ? 'أمس، 14:30' : 'Yesterday, 14:30',
                    distance: '950 km',
                    duration: '9h 20m',
                    isAr: isAr,
                    color: AppColors.primary,
                  ),
                  _TripCard(
                    from: isAr ? 'جدة' : 'Jeddah',
                    to: isAr ? 'مكة المكرمة' : 'Makkah',
                    date: isAr ? 'قبل يومين' : '2 days ago',
                    distance: '80 km',
                    duration: '1h 10m',
                    isAr: isAr,
                    color: AppColors.secondary,
                  ),
                  const SizedBox(height: 16),
                  _SectionLabel(isAr ? 'الشهر الماضي' : 'Last Month'),
                  const SizedBox(height: 8),
                  _TripCard(
                    from: isAr ? 'المدينة المنورة' : 'Madinah',
                    to: isAr ? 'مكة المكرمة' : 'Makkah',
                    date: isAr ? '10 مايو' : 'May 10',
                    distance: '420 km',
                    duration: '4h 05m',
                    isAr: isAr,
                    color: AppColors.info,
                  ),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {},
          backgroundColor: AppColors.primary,
          icon: const Icon(Icons.add_rounded, color: Colors.white),
          label: Text(
            isAr ? 'رحلة جديدة' : 'New Trip',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final bool isAr;

  const _StatsRow({required this.isAr});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatItem(
              value: '12',
              label: isAr ? 'إجمالي الرحلات' : 'Total Trips',
              icon: Icons.map_rounded),
          _Divider(),
          _StatItem(
              value: '2,450',
              label: isAr ? 'كم مقطوعة' : 'km Traveled',
              icon: Icons.route_rounded),
          _Divider(),
          _StatItem(
              value: '48h',
              label: isAr ? 'وقت السفر' : 'Travel Time',
              icon: Icons.access_time_rounded),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
        width: 1, height: 40, color: Colors.white.withOpacity(0.3));
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;

  const _StatItem(
      {required this.value, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 18),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700)),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;

  const _SectionLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Text(label,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15));
  }
}

class _TripCard extends StatelessWidget {
  final String from;
  final String to;
  final String date;
  final String distance;
  final String duration;
  final bool isAr;
  final Color color;

  const _TripCard({
    required this.from,
    required this.to,
    required this.date,
    required this.distance,
    required this.duration,
    required this.isAr,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Column(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle, color: AppColors.primary),
                  ),
                  Container(width: 2, height: 24, color: color.withOpacity(0.3)),
                  Container(
                    width: 10,
                    height: 10,
                    decoration:
                        BoxDecoration(shape: BoxShape.circle, color: color),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(from,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                    const SizedBox(height: 16),
                    Text(to,
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: color)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(distance,
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: color,
                          fontSize: 15)),
                  Text(duration,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.onSurfaceVariant)),
                ],
              ),
            ],
          ),
          const Divider(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.calendar_today_rounded,
                      size: 14, color: AppColors.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text(date,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.onSurfaceVariant)),
                ],
              ),
              Row(
                children: [
                  _ChipBtn(
                      icon: Icons.map_rounded,
                      label: isAr ? 'عرض' : 'View',
                      color: color),
                  const SizedBox(width: 8),
                  _ChipBtn(
                      icon: Icons.delete_outline_rounded,
                      label: isAr ? 'حذف' : 'Delete',
                      color: AppColors.error),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChipBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _ChipBtn(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 13),
            const SizedBox(width: 4),
            Text(label,
                style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
