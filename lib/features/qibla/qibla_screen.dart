import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/providers/settings_provider.dart';
import '../../shared/providers/prayer_provider.dart';
import '../../core/services/prayer_time_service.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  double _compassHeading = 0.0;
  double _qiblaAngle = 248.0; // Default Riyadh qibla
  bool _nearQibla = false;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.95, end: 1.05).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
    _simulateCompass();
  }

  void _simulateCompass() {
    Future.delayed(const Duration(milliseconds: 120), () {
      if (!mounted) return;
      setState(() {
        _compassHeading = (_compassHeading + 1.5) % 360;
        final diff = (_qiblaAngle - _compassHeading + 360) % 360;
        _nearQibla = diff < 10 || diff > 350;
      });
      _simulateCompass();
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final isAr = ref.watch(settingsProvider).locale.languageCode == 'ar';
        final pState = ref.watch(prayerProvider);
        _qiblaAngle = PrayerTimeService.qiblaDirection(pState.latitude, pState.longitude);

        return Directionality(
          textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
          child: Scaffold(
            appBar: AppBar(
              title: Text(isAr ? 'اتجاه القبلة' : 'Qibla Direction'),
              leading: BackButton(onPressed: () => Navigator.pop(context)),
              actions: [
                IconButton(icon: const Icon(Icons.info_outline_rounded), onPressed: () => _showInfo(context, isAr)),
              ],
            ),
            body: Column(
              children: [
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _LocationChip(city: pState.cityName, isAr: isAr),
                        const SizedBox(height: 32),
                        AnimatedBuilder(
                          animation: _pulseAnim,
                          builder: (context, _) => _CompassWidget(
                            qiblaAngle: _qiblaAngle, heading: _compassHeading,
                            pulseScale: _nearQibla ? _pulseAnim.value : 1.0,
                            nearQibla: _nearQibla,
                          ),
                        ),
                        const SizedBox(height: 32),
                        _InfoRow(qiblaAngle: _qiblaAngle, heading: _compassHeading, isAr: isAr),
                      ],
                    ),
                  ),
                ),
                if (_nearQibla) _QiblaReachedBanner(isAr: isAr),
                _BottomCard(isAr: isAr),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showInfo(BuildContext ctx, bool isAr) {
    showModalBottomSheet(
      context: ctx,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(isAr ? 'كيفية استخدام البوصلة' : 'How to use the compass',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
          const SizedBox(height: 16),
          _InfoStep('1', isAr ? 'أمسك الجهاز بشكل أفقي مستوياً' : 'Hold your device flat and level', Icons.phone_android_rounded),
          _InfoStep('2', isAr ? 'ابتعد عن المعادن والمغناطيس' : 'Stay away from metals and magnets', Icons.warning_amber_rounded),
          _InfoStep('3', isAr ? 'حرّك الجهاز برقم 8 للمعايرة' : 'Move in a figure-8 to calibrate', Icons.refresh_rounded),
          _InfoStep('4', isAr ? 'اتجه حتى يشير السهم نحو القبلة' : 'Turn until the arrow points to Qibla', Icons.explore_rounded),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }
}

class _InfoStep extends StatelessWidget {
  final String num, text; final IconData icon;
  const _InfoStep(this.num, this.text, this.icon);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(children: [
      Container(width: 28, height: 28, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.primaryContainer),
          child: Center(child: Text(num, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primaryDark, fontSize: 13)))),
      const SizedBox(width: 12),
      Icon(icon, color: AppColors.primary, size: 20),
      const SizedBox(width: 8),
      Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
    ]),
  );
}

class _LocationChip extends StatelessWidget {
  final String city; final bool isAr;
  const _LocationChip({required this.city, required this.isAr});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(color: AppColors.primaryContainer, borderRadius: BorderRadius.circular(20)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.location_on_rounded, color: AppColors.primaryDark, size: 16),
      const SizedBox(width: 6),
      Text(city, style: const TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.w600, fontSize: 13)),
      const SizedBox(width: 4),
      Text(isAr ? '← القبلة' : '← Qibla', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 13)),
    ]),
  );
}

class _CompassWidget extends StatelessWidget {
  final double qiblaAngle, heading, pulseScale;
  final bool nearQibla;
  const _CompassWidget({required this.qiblaAngle, required this.heading, required this.pulseScale, required this.nearQibla});

  @override
  Widget build(BuildContext context) {
    final relativeAngle = (qiblaAngle - heading) * math.pi / 180;
    return Transform.scale(
      scale: pulseScale,
      child: SizedBox(width: 290, height: 290,
        child: Stack(alignment: Alignment.center, children: [
          Container(width: 290, height: 290, decoration: BoxDecoration(shape: BoxShape.circle,
              gradient: RadialGradient(colors: [(nearQibla ? AppColors.secondary : AppColors.primary).withOpacity(0.08), Colors.transparent]))),
          Container(width: 270, height: 270, decoration: BoxDecoration(shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary.withOpacity(0.15), width: 2))),
          SizedBox(width: 270, height: 270, child: CustomPaint(painter: _TickPainter())),
          Container(width: 220, height: 220, decoration: BoxDecoration(shape: BoxShape.circle,
              color: Theme.of(context).cardTheme.color,
              boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.12), blurRadius: 20, spreadRadius: 2),
                if (nearQibla) BoxShadow(color: AppColors.secondary.withOpacity(0.3), blurRadius: 30, spreadRadius: 5)])),
          // Qibla needle
          Transform.rotate(angle: relativeAngle,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: nearQibla ? AppColors.secondary : AppColors.secondary.withOpacity(0.8),
                    shape: BoxShape.circle, boxShadow: [BoxShadow(color: AppColors.secondary.withOpacity(0.4), blurRadius: 10)]),
                child: const Icon(Icons.mosque_rounded, color: Colors.white, size: 18)),
              Container(width: 6, height: 85, decoration: BoxDecoration(
                gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [AppColors.secondary, AppColors.secondaryLight, Colors.transparent]),
                borderRadius: BorderRadius.circular(3))),
            ])),
          // North
          Transform.rotate(angle: (-heading) * math.pi / 180,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 4, height: 50, decoration: BoxDecoration(color: AppColors.error.withOpacity(0.6), borderRadius: BorderRadius.circular(2))),
              Container(width: 4, height: 50, decoration: BoxDecoration(color: AppColors.onSurfaceVariant.withOpacity(0.3), borderRadius: BorderRadius.circular(2))),
            ])),
          _CardinalLabel(label: 'N', angle: (-heading) * math.pi / 180, radius: 120),
          _CardinalLabel(label: 'S', angle: (-heading + 180) * math.pi / 180, radius: 120),
          _CardinalLabel(label: 'E', angle: (-heading + 90) * math.pi / 180, radius: 120),
          _CardinalLabel(label: 'W', angle: (-heading + 270) * math.pi / 180, radius: 120),
          Container(width: 16, height: 16, decoration: BoxDecoration(shape: BoxShape.circle,
              color: nearQibla ? AppColors.secondary : AppColors.primary,
              boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 8)])),
        ]),
      ),
    );
  }
}

class _CardinalLabel extends StatelessWidget {
  final String label; final double angle, radius;
  const _CardinalLabel({required this.label, required this.angle, required this.radius});
  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: Offset(radius * math.sin(angle), -radius * math.cos(angle)),
    child: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary)),
  );
}

class _TickPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    final p = Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    for (var i = 0; i < 72; i++) {
      final angle = i * 5 * math.pi / 180;
      final isMajor = i % 9 == 0;
      final tickLen = isMajor ? 14.0 : 6.0;
      p.strokeWidth = isMajor ? 2.0 : 1.0;
      p.color = AppColors.primary.withOpacity(isMajor ? 0.4 : 0.2);
      canvas.drawLine(Offset(center.dx + (r - 2) * math.cos(angle), center.dy + (r - 2) * math.sin(angle)),
          Offset(center.dx + (r - 2 - tickLen) * math.cos(angle), center.dy + (r - 2 - tickLen) * math.sin(angle)), p);
    }
  }
  @override bool shouldRepaint(_) => false;
}

class _InfoRow extends StatelessWidget {
  final double qiblaAngle, heading; final bool isAr;
  const _InfoRow({required this.qiblaAngle, required this.heading, required this.isAr});
  @override
  Widget build(BuildContext context) {
    final diff = (qiblaAngle - heading + 360) % 360;
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      _InfoChip(label: isAr ? 'اتجاه القبلة' : 'Qibla', value: '${qiblaAngle.toStringAsFixed(0)}°', color: AppColors.secondary, icon: Icons.mosque_rounded),
      const SizedBox(width: 12),
      _InfoChip(label: isAr ? 'البوصلة' : 'Compass', value: '${heading.toStringAsFixed(0)}°', color: AppColors.primary, icon: Icons.explore_rounded),
      const SizedBox(width: 12),
      _InfoChip(label: isAr ? 'الانحراف' : 'Offset', value: '${diff.toStringAsFixed(0)}°',
          color: diff < 20 || diff > 340 ? AppColors.success : AppColors.warning, icon: Icons.compare_arrows_rounded),
    ]);
  }
}

class _InfoChip extends StatelessWidget {
  final String label, value; final Color color; final IconData icon;
  const _InfoChip({required this.label, required this.value, required this.color, required this.icon});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(14), border: Border.all(color: color.withOpacity(0.2))),
    child: Column(children: [Icon(icon, color: color, size: 16), const SizedBox(height: 4),
      Text(value, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: color)),
      Text(label, style: const TextStyle(fontSize: 9, color: AppColors.onSurfaceVariant))]),
  );
}

class _QiblaReachedBanner extends StatelessWidget {
  final bool isAr;
  const _QiblaReachedBanner({required this.isAr});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppColors.secondary, AppColors.secondaryLight]),
        borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: AppColors.secondary.withOpacity(0.3), blurRadius: 12)]),
    child: Row(children: [
      const Icon(Icons.mosque_rounded, color: Colors.white, size: 24), const SizedBox(width: 10),
      Text(isAr ? '🕋 أنت تتجه نحو القبلة!' : '🕋 You are facing the Qibla!',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
    ]),
  );
}

class _BottomCard extends StatelessWidget {
  final bool isAr;
  const _BottomCard({required this.isAr});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.all(16),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: AppColors.info.withOpacity(0.08), borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.info.withOpacity(0.15))),
    child: Row(children: [
      const Icon(Icons.tips_and_updates_rounded, color: AppColors.info, size: 20), const SizedBox(width: 10),
      Expanded(child: Text(isAr ? 'للمعايرة: حرّك جهازك على شكل رقم 8 في الهواء ثلاث مرات' : 'To calibrate: move your device in a figure-8 pattern three times',
          style: const TextStyle(fontSize: 12, color: AppColors.info))),
    ]),
  );
}
