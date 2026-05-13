import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/providers/settings_provider.dart';

class MapsScreen extends ConsumerStatefulWidget {
  const MapsScreen({super.key});

  @override
  ConsumerState<MapsScreen> createState() => _MapsScreenState();
}

class _MapsScreenState extends ConsumerState<MapsScreen> {
  bool _tripStarted = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAr = ref.watch(settingsProvider).locale.languageCode == 'ar';

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: Stack(
          children: [
            // Map placeholder
            _MapPlaceholder(),
            // Top search bar
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Search bar
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 15,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back_rounded),
                            onPressed: () => Navigator.pop(context),
                          ),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              decoration: InputDecoration(
                                hintText: isAr
                                    ? 'ابحث عن وجهتك...'
                                    : 'Search destination...',
                                border: InputBorder.none,
                                filled: false,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.search_rounded,
                                color: AppColors.primary),
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Quick destinations
                    if (!_tripStarted) _QuickDests(isAr: isAr),
                  ],
                ),
              ),
            ),
            // Bottom panel
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _BottomPanel(
                isAr: isAr,
                tripStarted: _tripStarted,
                onStartTrip: () => setState(() => _tripStarted = true),
                onEndTrip: () => setState(() => _tripStarted = false),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE8EDF0),
      child: CustomPaint(
        painter: _MapGridPainter(),
        child: Stack(
          children: [
            // Simulated roads
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.8),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.my_location_rounded,
                        color: AppColors.primary, size: 32),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.6)
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke;

    // Horizontal roads
    for (var i = 1; i < 6; i++) {
      canvas.drawLine(
        Offset(0, size.height * i / 6),
        Offset(size.width, size.height * i / 6),
        paint,
      );
    }
    // Vertical roads
    for (var i = 1; i < 4; i++) {
      canvas.drawLine(
        Offset(size.width * i / 4, 0),
        Offset(size.width * i / 4, size.height),
        paint,
      );
    }

    // Blocks color
    final blockPaint = Paint()
      ..color = const Color(0xFFD5E0D0).withOpacity(0.5)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
        Rect.fromLTWH(size.width * 0.05, size.height * 0.1, size.width * 0.2,
            size.height * 0.12),
        blockPaint);
    canvas.drawRect(
        Rect.fromLTWH(size.width * 0.3, size.height * 0.25, size.width * 0.15,
            size.height * 0.1),
        blockPaint);
    canvas.drawRect(
        Rect.fromLTWH(size.width * 0.55, size.height * 0.15, size.width * 0.3,
            size.height * 0.08),
        blockPaint);
  }

  @override
  bool shouldRepaint(_MapGridPainter oldDelegate) => false;
}

class _QuickDests extends StatelessWidget {
  final bool isAr;

  const _QuickDests({required this.isAr});

  @override
  Widget build(BuildContext context) {
    final dests = [
      isAr ? 'المنزل' : 'Home',
      isAr ? 'العمل' : 'Work',
      isAr ? 'المسجد' : 'Mosque',
      isAr ? 'المستشفى' : 'Hospital',
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: dests
            .map((d) => Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 8),
                    ],
                  ),
                  child: Text(d,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w500)),
                ))
            .toList(),
      ),
    );
  }
}

class _BottomPanel extends StatelessWidget {
  final bool isAr;
  final bool tripStarted;
  final VoidCallback onStartTrip;
  final VoidCallback onEndTrip;

  const _BottomPanel({
    required this.isAr,
    required this.tripStarted,
    required this.onStartTrip,
    required this.onEndTrip,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
          20, 12, 20, MediaQuery.of(context).padding.bottom + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          if (!tripStarted) ...[
            _InfoRow(
              icon: Icons.location_on_rounded,
              label: isAr ? 'من: موقعي الحالي' : 'From: Current Location',
              color: AppColors.primary,
            ),
            const SizedBox(height: 8),
            _InfoRow(
              icon: Icons.flag_rounded,
              label: isAr ? 'إلى: اختر الوجهة' : 'To: Choose Destination',
              color: AppColors.secondary,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onStartTrip,
                icon: const Icon(Icons.navigation_rounded),
                label: Text(isAr ? 'بدء الرحلة' : 'Start Trip'),
              ),
            ),
          ] else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _TripStat(
                    label: isAr ? 'المسافة' : 'Distance',
                    value: '12.5 km',
                    color: AppColors.primary),
                _TripStat(
                    label: isAr ? 'الوقت' : 'Time',
                    value: '18 min',
                    color: AppColors.secondary),
                _TripStat(
                    label: isAr ? 'السرعة' : 'Speed',
                    value: '60 km/h',
                    color: AppColors.info),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onEndTrip,
                    icon: const Icon(Icons.stop_rounded, color: AppColors.error),
                    label: Text(
                      isAr ? 'إنهاء الرحلة' : 'End Trip',
                      style: const TextStyle(color: AppColors.error),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.error),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.bookmark_add_rounded),
                    label: Text(isAr ? 'حفظ الرحلة' : 'Save Trip'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoRow(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 10),
        Text(label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      ],
    );
  }
}

class _TripStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _TripStat(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                fontSize: 20, fontWeight: FontWeight.w700, color: color)),
        Text(label,
            style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
      ],
    );
  }
}
