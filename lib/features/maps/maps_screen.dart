import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/services/route_service.dart';
import '../../shared/providers/settings_provider.dart';

class MapsScreen extends StatefulWidget {
  const MapsScreen({super.key});

  @override
  State<MapsScreen> createState() => _MapsScreenState();
}

class _MapsScreenState extends State<MapsScreen>
    with SingleTickerProviderStateMixin {
  bool _tripStarted = false;
  bool _showRoutes = false;
  bool _isSearching = false;
  String _destination = '';
  List<RouteInfo> _routes = [];
  RouteInfo? _selectedRoute;
  late TabController _routeTabCtrl;
  final _searchCtrl = TextEditingController();
  final List<String> _suggestions = [];

  @override
  void initState() {
    super.initState();
    _routeTabCtrl = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _routeTabCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _search(String q) {
    setState(() {
      _destination = q;
      _isSearching = q.isNotEmpty;
    });
  }

  void _selectDest(String dest) {
    _searchCtrl.text = dest;
    setState(() {
      _destination = dest;
      _isSearching = false;
      _routes = RouteService.generateRoutes(from: 'موقعي', to: dest, baseDist: 45);
      _selectedRoute = _routes.first;
      _showRoutes = true;
    });
  }

  void _startTrip() {
    if (_selectedRoute == null) return;
    setState(() { _tripStarted = true; _showRoutes = false; });
  }

  void _endTrip() => setState(() { _tripStarted = false; _showRoutes = false; _destination = ''; _searchCtrl.clear(); });

  @override
  Widget build(BuildContext context) {
    return Consumer(builder: (context, ref, _) {
    final isAr = ref.watch(settingsProvider).locale.languageCode == 'ar';

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: Stack(
          children: [
            _MapView(tripStarted: _tripStarted, selectedRoute: _selectedRoute),
            SafeArea(
              child: Column(
                children: [
                  _SearchBar(
                    isAr: isAr, controller: _searchCtrl,
                    onChanged: _search, onBack: () => Navigator.pop(context),
                  ),
                  if (_isSearching) _SuggestionsOverlay(isAr: isAr, onSelect: _selectDest),
                  if (!_isSearching && !_tripStarted && !_showRoutes)
                    _QuickDestChips(isAr: isAr, onSelect: _selectDest),
                ],
              ),
            ),
            if (_showRoutes && !_tripStarted)
              _RouteComparisonPanel(
                isAr: isAr, routes: _routes, selected: _selectedRoute,
                tabCtrl: _routeTabCtrl,
                onSelect: (r) => setState(() => _selectedRoute = r),
                onStart: _startTrip,
              ),
            if (_tripStarted)
              _ActiveTripPanel(isAr: isAr, route: _selectedRoute!, onEnd: _endTrip),
          ],
        ),
      ),
    );
    }); // Consumer
  }
}

class _MapView extends StatelessWidget {
  final bool tripStarted;
  final RouteInfo? selectedRoute;
  const _MapView({required this.tripStarted, this.selectedRoute});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFDDE9E4),
      child: CustomPaint(
        painter: _MapPainter(tripStarted: tripStarted, hasRoute: selectedRoute != null),
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 20, spreadRadius: 4)],
            ),
            child: Icon(Icons.my_location_rounded, color: AppColors.primary, size: tripStarted ? 28 : 26),
          ),
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  final bool tripStarted, hasRoute;
  const _MapPainter({required this.tripStarted, required this.hasRoute});

  @override
  void paint(Canvas canvas, Size size) {
    // Roads
    final roadPaint = Paint()..color = Colors.white.withOpacity(0.65)..strokeWidth = 10..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(0, size.height * 0.4), Offset(size.width, size.height * 0.4), roadPaint);
    canvas.drawLine(Offset(size.width * 0.3, 0), Offset(size.width * 0.3, size.height), roadPaint);
    canvas.drawLine(Offset(0, size.height * 0.7), Offset(size.width, size.height * 0.7), roadPaint);
    canvas.drawLine(Offset(size.width * 0.7, 0), Offset(size.width * 0.7, size.height), roadPaint);
    // Blocks
    final blk = Paint()..color = const Color(0xFFC5D9CC).withOpacity(0.5)..style = PaintingStyle.fill;
    for (final r in [
      Rect.fromLTWH(size.width * 0.05, size.height * 0.1, size.width * 0.2, size.height * 0.25),
      Rect.fromLTWH(size.width * 0.35, size.height * 0.08, size.width * 0.3, size.height * 0.28),
      Rect.fromLTWH(size.width * 0.05, size.height * 0.45, size.width * 0.2, size.height * 0.2),
      Rect.fromLTWH(size.width * 0.35, size.height * 0.45, size.width * 0.3, size.height * 0.2),
      Rect.fromLTWH(size.width * 0.75, size.height * 0.1, size.width * 0.2, size.height * 0.55),
    ]) canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(6)), blk);

    if (hasRoute) {
      final routePaint = Paint()
        ..color = AppColors.primary.withOpacity(0.7)..strokeWidth = 5
        ..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
      final path = Path()
        ..moveTo(size.width * 0.5, size.height * 0.5)
        ..cubicTo(size.width * 0.5, size.height * 0.35, size.width * 0.7, size.height * 0.35, size.width * 0.7, size.height * 0.2);
      canvas.drawPath(path, routePaint);
      // Destination pin
      final pin = Paint()..color = AppColors.error..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(size.width * 0.7, size.height * 0.18), 8, pin);
    }
  }
  @override bool shouldRepaint(_MapPainter o) => o.tripStarted != tripStarted || o.hasRoute != hasRoute;
}

class _SearchBar extends StatelessWidget {
  final bool isAr;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onBack;
  const _SearchBar({required this.isAr, required this.controller, required this.onChanged, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 16, offset: const Offset(0, 4))],
        ),
        child: Row(children: [
          IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: onBack),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              decoration: InputDecoration(
                hintText: isAr ? 'ابحث عن وجهتك...' : 'Search destination...',
                border: InputBorder.none, filled: false, contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          IconButton(icon: const Icon(Icons.search_rounded, color: AppColors.primary), onPressed: () {}),
        ]),
      ),
    );
  }
}

class _SuggestionsOverlay extends StatelessWidget {
  final bool isAr;
  final ValueChanged<String> onSelect;
  const _SuggestionsOverlay({required this.isAr, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final places = isAr
        ? ['المسجد الحرام، مكة', 'المسجد النبوي، المدينة', 'برج المملكة، الرياض', 'المطار الدولي، جدة', 'مستشفى الملك عبدالعزيز']
        : ['Grand Mosque, Makkah', 'Prophet\'s Mosque, Madinah', 'Kingdom Tower, Riyadh', 'King Abdulaziz Airport', 'King Fahad Medical City'];
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12)],
      ),
      child: Column(
        children: places.map((p) => ListTile(
          leading: const Icon(Icons.location_on_rounded, color: AppColors.primary, size: 20),
          title: Text(p, style: const TextStyle(fontSize: 13)),
          onTap: () => onSelect(p),
          dense: true,
        )).toList(),
      ),
    );
  }
}

class _QuickDestChips extends StatelessWidget {
  final bool isAr;
  final ValueChanged<String> onSelect;
  const _QuickDestChips({required this.isAr, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final chips = isAr
        ? [('المسجد', Icons.mosque_rounded), ('المستشفى', Icons.local_hospital_rounded), ('الوقود', Icons.local_gas_station_rounded), ('المطار', Icons.flight_rounded)]
        : [('Mosque', Icons.mosque_rounded), ('Hospital', Icons.local_hospital_rounded), ('Gas', Icons.local_gas_station_rounded), ('Airport', Icons.flight_rounded)];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: chips.map((c) => GestureDetector(
            onTap: () => onSelect(c.$1),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8)],
              ),
              child: Row(children: [
                Icon(c.$2, size: 16, color: AppColors.primary),
                const SizedBox(width: 6),
                Text(c.$1, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              ]),
            ),
          )).toList(),
        ),
      ),
    );
  }
}

class _RouteComparisonPanel extends StatelessWidget {
  final bool isAr;
  final List<RouteInfo> routes;
  final RouteInfo? selected;
  final TabController tabCtrl;
  final ValueChanged<RouteInfo> onSelect;
  final VoidCallback onStart;
  const _RouteComparisonPanel({required this.isAr, required this.routes, required this.selected,
    required this.tabCtrl, required this.onSelect, required this.onStart});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 0, left: 0, right: 0,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 20, offset: const Offset(0, -5))],
        ),
        padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.of(context).padding.bottom + 16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.withOpacity(0.3), borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          Row(children: [
            const Icon(Icons.compare_arrows_rounded, color: AppColors.primary, size: 22),
            const SizedBox(width: 8),
            Text(isAr ? 'اختر أفضل طريق' : 'Choose Best Route',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          ]),
          const SizedBox(height: 14),
          SizedBox(
            height: 148,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: routes.length,
              itemBuilder: (ctx, i) => _RouteCard(
                route: routes[i], isSelected: selected?.id == routes[i].id,
                isAr: isAr, onTap: () => onSelect(routes[i]),
              ),
            ),
          ),
          if (selected != null) ...[
            const SizedBox(height: 12),
            _SelectedRouteDetails(route: selected!, isAr: isAr),
            const SizedBox(height: 14),
          ],
          SizedBox(
            width: double.infinity, height: 52,
            child: ElevatedButton.icon(
              onPressed: selected != null ? onStart : null,
              icon: const Icon(Icons.navigation_rounded),
              label: Text(isAr ? 'بدء الملاحة' : 'Start Navigation',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ),
        ]),
      ),
    );
  }
}

class _RouteCard extends StatelessWidget {
  final RouteInfo route; final bool isSelected, isAr; final VoidCallback onTap;
  const _RouteCard({required this.route, required this.isSelected, required this.isAr, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = _typeColor(route.type);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 130,
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.12) : Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? color : Colors.grey.withOpacity(0.2), width: isSelected ? 2 : 1),
          boxShadow: isSelected ? [BoxShadow(color: color.withOpacity(0.2), blurRadius: 12)] : [],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
              child: Icon(_typeIcon(route.type), color: color, size: 16),
            ),
            const Spacer(),
            if (route.isRecommended) Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: AppColors.success, borderRadius: BorderRadius.circular(8)),
              child: Text(isAr ? 'موصى به' : 'Best', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
            ),
          ]),
          const SizedBox(height: 8),
          Text(isAr ? route.nameAr : route.nameEn, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: color)),
          const SizedBox(height: 6),
          Text(isAr ? route.durationText : route.durationTextEn, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          Text(isAr ? route.distanceText : route.distanceTextEn, style: const TextStyle(fontSize: 11, color: AppColors.onSurfaceVariant)),
          const Spacer(),
          _ScoreBar(score: route.score, color: color),
        ]),
      ),
    );
  }

  Color _typeColor(RouteType t) {
    switch (t) {
      case RouteType.fastest: return AppColors.primary;
      case RouteType.shortest: return AppColors.info;
      case RouteType.safest: return AppColors.success;
      case RouteType.economic: return AppColors.secondary;
    }
  }

  IconData _typeIcon(RouteType t) {
    switch (t) {
      case RouteType.fastest: return Icons.speed_rounded;
      case RouteType.shortest: return Icons.straighten_rounded;
      case RouteType.safest: return Icons.shield_rounded;
      case RouteType.economic: return Icons.eco_rounded;
    }
  }
}

class _ScoreBar extends StatelessWidget {
  final int score; final Color color;
  const _ScoreBar({required this.score, required this.color});

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text('Score', style: const TextStyle(fontSize: 9, color: AppColors.onSurfaceVariant)),
      Text('$score%', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: color)),
    ]),
    const SizedBox(height: 3),
    ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(value: score / 100, backgroundColor: color.withOpacity(0.15), valueColor: AlwaysStoppedAnimation(color), minHeight: 4),
    ),
  ]);
}

class _SelectedRouteDetails extends StatelessWidget {
  final RouteInfo route; final bool isAr;
  const _SelectedRouteDetails({required this.route, required this.isAr});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withOpacity(0.15)),
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        _StatChip(Icons.access_time_rounded, isAr ? route.durationText : route.durationTextEn, isAr ? 'الوقت' : 'Time', AppColors.primary),
        _StatChip(Icons.straighten_rounded, isAr ? route.distanceText : route.distanceTextEn, isAr ? 'المسافة' : 'Distance', AppColors.info),
        _StatChip(Icons.local_gas_station_rounded, '${route.fuelEstimateLiters.toStringAsFixed(1)}L', isAr ? 'الوقود' : 'Fuel', AppColors.secondary),
        _StatChip(Icons.traffic_rounded, isAr ? route.trafficAr : route.trafficEn, isAr ? 'الازدحام' : 'Traffic',
            route.trafficLevel == 'high' ? AppColors.error : route.trafficLevel == 'medium' ? AppColors.warning : AppColors.success),
      ]),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon; final String value, label; final Color color;
  const _StatChip(this.icon, this.value, this.label, this.color);

  @override
  Widget build(BuildContext context) => Column(children: [
    Icon(icon, color: color, size: 18),
    const SizedBox(height: 3),
    Text(value, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: color)),
    Text(label, style: const TextStyle(fontSize: 10, color: AppColors.onSurfaceVariant)),
  ]);
}

class _ActiveTripPanel extends StatefulWidget {
  final bool isAr; final RouteInfo route; final VoidCallback onEnd;
  const _ActiveTripPanel({required this.isAr, required this.route, required this.onEnd});

  @override
  State<_ActiveTripPanel> createState() => _ActiveTripPanelState();
}

class _ActiveTripPanelState extends State<_ActiveTripPanel> {
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 0, left: 0, right: 0,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 20, offset: const Offset(0, -5))],
        ),
        padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.of(context).padding.bottom + 16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.withOpacity(0.3), borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 14),
          // Next direction
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryLight]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(children: [
              const Icon(Icons.turn_right_rounded, color: Colors.white, size: 32),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.isAr ? 'انعطف يميناً' : 'Turn right', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                Text(widget.isAr ? 'بعد 300 متر' : 'In 300 meters', style: const TextStyle(color: Colors.white70, fontSize: 13)),
              ])),
              const Icon(Icons.volume_up_rounded, color: Colors.white70),
            ]),
          ),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _TripStat(widget.isAr ? 'المتبقي' : 'Remaining', '${(widget.route.distanceKm * 0.6).toStringAsFixed(1)} km', AppColors.primary),
            _TripStat(widget.isAr ? 'الوصول' : 'ETA', '14:35', AppColors.secondary),
            _TripStat(widget.isAr ? 'الوقود' : 'Fuel', '${(widget.route.fuelEstimateLiters * 0.6).toStringAsFixed(1)} L', AppColors.info),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: widget.onEnd,
                icon: const Icon(Icons.stop_rounded, color: AppColors.error),
                label: Text(widget.isAr ? 'إنهاء' : 'End', style: const TextStyle(color: AppColors.error)),
                style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.error)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => setState(() => _saved = true),
                icon: Icon(_saved ? Icons.bookmark_rounded : Icons.bookmark_add_rounded),
                label: Text(widget.isAr ? (_saved ? 'محفوظة' : 'حفظ') : (_saved ? 'Saved' : 'Save')),
                style: _saved ? ElevatedButton.styleFrom(backgroundColor: AppColors.success) : null,
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}

class _TripStat extends StatelessWidget {
  final String label, value; final Color color;
  const _TripStat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) => Column(children: [
    Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: color)),
    Text(label, style: const TextStyle(fontSize: 11, color: AppColors.onSurfaceVariant)),
  ]);
}
