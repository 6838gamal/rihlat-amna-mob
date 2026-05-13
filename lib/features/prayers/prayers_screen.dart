import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/providers/settings_provider.dart';
import '../../shared/providers/prayer_provider.dart';
import '../../core/services/prayer_time_service.dart';
import '../../shared/widgets/shimmer_loading.dart';

class PrayersScreen extends ConsumerWidget {
  const PrayersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAr = ref.watch(settingsProvider).locale.languageCode == 'ar';
    final state = ref.watch(prayerProvider);

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(isAr ? 'أوقات الصلاة' : 'Prayer Times'),
          leading: BackButton(onPressed: () => Navigator.pop(context)),
          actions: [
            IconButton(icon: const Icon(Icons.my_location_rounded, color: AppColors.primary), onPressed: () {}),
          ],
        ),
        body: state.isLoading
            ? _LoadingState()
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _NextPrayerHero(isAr: isAr, state: state),
                  const SizedBox(height: 16),
                  _LocationCard(isAr: isAr, city: state.cityName),
                  const SizedBox(height: 16),
                  if (state.times != null)
                    ...state.times!.allPrayers.asMap().entries.map(
                      (e) => _PrayerCard(entry: e.value, index: e.key, isAr: isAr),
                    ),
                  const SizedBox(height: 16),
                  _MethodCard(isAr: isAr),
                  const SizedBox(height: 20),
                ],
              ),
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: List.generate(7, (_) => const ShimmerCard(height: 72)),
    );
  }
}

class _NextPrayerHero extends StatelessWidget {
  final bool isAr;
  final PrayerState state;
  const _NextPrayerHero({required this.isAr, required this.state});

  @override
  Widget build(BuildContext context) {
    final remaining = state.times?.timeToNextPrayer ?? Duration.zero;
    final h = remaining.inHours;
    final m = remaining.inMinutes % 60;
    final s = remaining.inSeconds % 60;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [AppColors.primaryDark, AppColors.primary, Color(0xFF3DAD82)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.35), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Column(children: [
        Text(isAr ? 'الصلاة القادمة' : 'Next Prayer', style: const TextStyle(color: Colors.white70, fontSize: 14)),
        const SizedBox(height: 6),
        Text(
          isAr ? (state.times?.nextPrayerName ?? '—') : (state.times?.nextPrayerNameEn ?? '—'),
          style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          state.times?.nextPrayerTime != null
              ? _formatTime(state.times!.nextPrayerTime)
              : '—',
          style: const TextStyle(color: Colors.white70, fontSize: 16),
        ),
        const SizedBox(height: 16),
        Text(isAr ? 'متبقي' : 'Remaining', style: const TextStyle(color: Colors.white60, fontSize: 12)),
        const SizedBox(height: 4),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _TimeUnit(value: h.toString().padLeft(2, '0'), label: isAr ? 'س' : 'h'),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: Text(':', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w300))),
          _TimeUnit(value: m.toString().padLeft(2, '0'), label: isAr ? 'د' : 'm'),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: Text(':', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w300))),
          _TimeUnit(value: s.toString().padLeft(2, '0'), label: isAr ? 'ث' : 's'),
        ]),
      ]),
    );
  }

  String _formatTime(DateTime t) {
    final h = t.hour > 12 ? t.hour - 12 : t.hour == 0 ? 12 : t.hour;
    final m = t.minute.toString().padLeft(2, '0');
    final p = t.hour >= 12 ? (isAr ? 'م' : 'PM') : (isAr ? 'ص' : 'AM');
    return '$h:$m $p';
  }
}

class _TimeUnit extends StatelessWidget {
  final String value, label;
  const _TimeUnit({required this.value, required this.label});

  @override
  Widget build(BuildContext context) => Column(children: [
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.18), borderRadius: BorderRadius.circular(12)),
      child: Text(value, style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w700, fontFeatures: [FontFeature.tabularFigures()])),
    ),
    const SizedBox(height: 4),
    Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
  ]);
}

class _LocationCard extends StatelessWidget {
  final bool isAr; final String city;
  const _LocationCard({required this.isAr, required this.city});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: AppColors.primaryContainer, borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.location_on_rounded, color: AppColors.primaryDark, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(isAr ? 'الموقع الحالي' : 'Current Location', style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
          Text(city, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
        ])),
        TextButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.refresh_rounded, size: 16),
          label: Text(isAr ? 'تحديث' : 'Update', style: const TextStyle(fontSize: 12)),
        ),
      ]),
    );
  }
}

class _PrayerCard extends StatelessWidget {
  final PrayerEntry entry; final int index; final bool isAr;
  const _PrayerCard({required this.entry, required this.index, required this.isAr});

  static const _icons = [Icons.brightness_3_rounded, Icons.wb_sunny_rounded, Icons.light_mode_rounded, Icons.wb_cloudy_rounded, Icons.wb_twilight_rounded, Icons.nightlight_round];
  static const _colors = [AppColors.fajrColor, AppColors.sunriseColor, AppColors.dhuhrColor, AppColors.asrColor, AppColors.maghribColor, AppColors.ishaColor];

  @override
  Widget build(BuildContext context) {
    final color = _colors[index.clamp(0, 5)];
    final icon = _icons[index.clamp(0, 5)];
    final isNext = !entry.isPassed && entry.nameEn != 'Sunrise';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isNext ? color.withOpacity(0.1) : Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isNext ? color.withOpacity(0.4) : Colors.transparent, width: 1.5),
        boxShadow: [BoxShadow(color: color.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Row(children: [
        Opacity(
          opacity: entry.isPassed ? 0.45 : 1.0,
          child: Container(
            width: 48, height: 48,
            decoration: BoxDecoration(color: color.withOpacity(0.15), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 24),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(isAr ? entry.nameAr : entry.nameEn,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: entry.isPassed ? AppColors.onSurfaceVariant : null)),
          if (isNext) Container(
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
            child: Text(isAr ? 'الصلاة القادمة' : 'Next prayer',
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)),
          ),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(entry.formattedTime, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: entry.isPassed ? AppColors.onSurfaceVariant : color)),
          if (entry.isPassed) Row(children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 14),
            const SizedBox(width: 4),
            Text(isAr ? 'مضت' : 'Passed', style: const TextStyle(fontSize: 11, color: AppColors.success)),
          ]),
        ]),
        const SizedBox(width: 8),
        IconButton(
          icon: Icon(Icons.notifications_none_rounded, color: color.withOpacity(0.6), size: 20),
          onPressed: () {},
        ),
      ]),
    );
  }
}

class _MethodCard extends StatelessWidget {
  final bool isAr;
  const _MethodCard({required this.isAr});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.info.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.info.withOpacity(0.2)),
      ),
      child: Row(children: [
        const Icon(Icons.info_outline_rounded, color: AppColors.info, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            isAr ? 'طريقة الحساب: رابطة العالم الإسلامي' : 'Calculation method: Muslim World League',
            style: const TextStyle(fontSize: 12, color: AppColors.info),
          ),
        ),
      ]),
    );
  }
}
