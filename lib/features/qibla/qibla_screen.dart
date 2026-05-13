import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/providers/settings_provider.dart';

class QiblaScreen extends ConsumerStatefulWidget {
  const QiblaScreen({super.key});

  @override
  ConsumerState<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends ConsumerState<QiblaScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;
  double _compassHeading = 0;
  double _qiblaAngle = 45; // Simulated qibla direction

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAr = ref.watch(settingsProvider).locale.languageCode == 'ar';

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text(isAr ? 'القبلة' : 'Qibla Direction'),
          leading: BackButton(onPressed: () => Navigator.pop(context)),
        ),
        body: Column(
          children: [
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Compass
                    AnimatedBuilder(
                      animation: _rotationController,
                      builder: (context, child) {
                        return _CompassWidget(
                          qiblaAngle: _qiblaAngle,
                          heading: _compassHeading,
                          animation: _rotationController.value,
                        );
                      },
                    ),
                    const SizedBox(height: 32),
                    _QiblaInfo(isAr: isAr, angle: _qiblaAngle),
                  ],
                ),
              ),
            ),
            _CalibrationCard(isAr: isAr),
          ],
        ),
      ),
    );
  }
}

class _CompassWidget extends StatelessWidget {
  final double qiblaAngle;
  final double heading;
  final double animation;

  const _CompassWidget(
      {required this.qiblaAngle,
      required this.heading,
      required this.animation});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer ring
        Container(
          width: 280,
          height: 280,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                AppColors.primary.withOpacity(0.1),
                AppColors.primaryLight.withOpacity(0.05),
              ],
            ),
            border: Border.all(
                color: AppColors.primary.withOpacity(0.2), width: 2),
          ),
        ),
        // Compass ticks
        SizedBox(
          width: 260,
          height: 260,
          child: CustomPaint(painter: _CompassTickPainter()),
        ),
        // Inner circle
        Container(
          width: 200,
          height: 200,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Theme.of(context).cardTheme.color,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.15),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
        ),
        // Qibla needle
        Transform.rotate(
          angle: (qiblaAngle - heading) * math.pi / 180,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 80,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.secondary, AppColors.secondaryLight],
                  ),
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.secondary.withOpacity(0.4),
                      blurRadius: 10,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.star_rounded, color: AppColors.secondary, size: 20),
            ],
          ),
        ),
        // Center dot
        Container(
          width: 20,
          height: 20,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary,
          ),
        ),
        // Kaaba icon at top
        Positioned(
          top: 20,
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.secondary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.mosque_rounded,
                color: AppColors.secondary, size: 22),
          ),
        ),
        // Cardinal directions
        ..._buildCardinals(),
      ],
    );
  }

  List<Widget> _buildCardinals() {
    const style = TextStyle(
        fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary);
    return [
      Positioned(
          top: 12, child: const Text('N', style: style)),
      Positioned(
          bottom: 12, child: const Text('S', style: style)),
      Positioned(
          left: 12, child: const Text('W', style: style)),
      Positioned(
          right: 12, child: const Text('E', style: style)),
    ];
  }
}

class _CompassTickPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final paint = Paint()
      ..color = AppColors.primary.withOpacity(0.3)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    for (var i = 0; i < 36; i++) {
      final angle = (i * 10) * math.pi / 180;
      final isMajor = i % 9 == 0;
      final tickLen = isMajor ? 16.0 : 8.0;
      final outerPt = Offset(
        center.dx + (radius - 2) * math.cos(angle),
        center.dy + (radius - 2) * math.sin(angle),
      );
      final innerPt = Offset(
        center.dx + (radius - 2 - tickLen) * math.cos(angle),
        center.dy + (radius - 2 - tickLen) * math.sin(angle),
      );
      canvas.drawLine(outerPt, innerPt, paint..strokeWidth = isMajor ? 2 : 1);
    }
  }

  @override
  bool shouldRepaint(_CompassTickPainter oldDelegate) => false;
}

class _QiblaInfo extends StatelessWidget {
  final bool isAr;
  final double angle;

  const _QiblaInfo({required this.isAr, required this.angle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      margin: const EdgeInsets.symmetric(horizontal: 32),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.06),
            blurRadius: 15,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.explore_rounded, color: AppColors.secondary),
          const SizedBox(width: 10),
          Column(
            children: [
              Text(
                isAr ? 'اتجاه القبلة' : 'Qibla Direction',
                style: const TextStyle(fontSize: 13, color: AppColors.onSurfaceVariant),
              ),
              Text(
                '${angle.toStringAsFixed(1)}°',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CalibrationCard extends StatelessWidget {
  final bool isAr;

  const _CalibrationCard({required this.isAr});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.info.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.info.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, color: AppColors.info, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isAr
                  ? 'لمعايرة البوصلة، حرّك جهازك على شكل رقم 8 في الهواء'
                  : 'To calibrate the compass, move your device in a figure-8 motion',
              style: const TextStyle(fontSize: 13, color: AppColors.info),
            ),
          ),
        ],
      ),
    );
  }
}
