import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/providers/settings_provider.dart';

class PrayersScreen extends ConsumerWidget {
  const PrayersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAr = ref.watch(settingsProvider).locale.languageCode == 'ar';

    final prayers = [
      _Prayer(isAr ? 'الفجر' : 'Fajr', '05:12', AppColors.fajrColor,
          Icons.brightness_3_rounded, false),
      _Prayer(isAr ? 'الشروق' : 'Sunrise', '06:35', AppColors.sunriseColor,
          Icons.wb_sunny_rounded, false),
      _Prayer(isAr ? 'الظهر' : 'Dhuhr', '12:15', AppColors.dhuhrColor,
          Icons.light_mode_rounded, true),
      _Prayer(isAr ? 'العصر' : 'Asr', '15:45', AppColors.asrColor,
          Icons.wb_cloudy_rounded, false),
      _Prayer(isAr ? 'المغرب' : 'Maghrib', '18:30', AppColors.maghribColor,
          Icons.wb_twilight_rounded, false),
      _Prayer(isAr ? 'العشاء' : 'Isha', '20:00', AppColors.ishaColor,
          Icons.nightlight_round, false),
    ];

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(isAr ? 'أوقات الصلاة' : 'Prayer Times'),
          leading: BackButton(onPressed: () => Navigator.pop(context)),
        ),
        body: Column(
          children: [
            _LocationHeader(isAr: isAr),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: prayers.length,
                itemBuilder: (context, i) =>
                    _PrayerCard(prayer: prayers[i], index: i),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Prayer {
  final String name;
  final String time;
  final Color color;
  final IconData icon;
  final bool isCurrent;

  const _Prayer(this.name, this.time, this.color, this.icon, this.isCurrent);
}

class _LocationHeader extends StatelessWidget {
  final bool isAr;

  const _LocationHeader({required this.isAr});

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
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.location_on_rounded,
                  color: Colors.white, size: 18),
              const SizedBox(width: 6),
              Text(
                isAr ? 'الرياض، المملكة العربية السعودية' : 'Riyadh, Saudi Arabia',
                style: const TextStyle(
                    color: Colors.white70, fontSize: 13),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {},
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.refresh_rounded,
                          color: Colors.white, size: 14),
                      const SizedBox(width: 4),
                      Text(isAr ? 'تحديث' : 'Update',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Column(
                children: [
                  Text(
                    isAr ? 'الصلاة القادمة' : 'Next Prayer',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '12:15',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    isAr ? 'الظهر' : 'Dhuhr',
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
              const SizedBox(width: 40),
              Column(
                children: [
                  Text(
                    isAr ? 'الوقت المتبقي' : 'Remaining',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '01:23',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    isAr ? 'ساعة:دقيقة' : 'hr:min',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PrayerCard extends StatelessWidget {
  final _Prayer prayer;
  final int index;

  const _PrayerCard({required this.prayer, required this.index});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300 + index * 60),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: prayer.isCurrent
            ? prayer.color.withOpacity(0.12)
            : Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: prayer.isCurrent
            ? Border.all(color: prayer.color, width: 1.5)
            : Border.all(color: Colors.transparent),
        boxShadow: [
          BoxShadow(
            color: prayer.color.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: prayer.color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(prayer.icon, color: prayer.color, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  prayer.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: prayer.isCurrent ? prayer.color : null,
                  ),
                ),
                if (prayer.isCurrent)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: prayer.color,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'الآن • Now',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
            ),
          ),
          Text(
            prayer.time,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: prayer.color,
            ),
          ),
          const SizedBox(width: 10),
          Icon(
            Icons.notifications_none_rounded,
            color: prayer.color.withOpacity(0.5),
            size: 20,
          ),
        ],
      ),
    );
  }
}
