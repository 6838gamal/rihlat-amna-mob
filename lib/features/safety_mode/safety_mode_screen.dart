import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/providers/settings_provider.dart';
import '../../shared/providers/dua_provider.dart';

class SafetyModeScreen extends StatefulWidget {
  const SafetyModeScreen({super.key});

  @override
  State<SafetyModeScreen> createState() => _SafetyModeScreenState();
}

class _SafetyModeScreenState extends State<SafetyModeScreen>
    with SingleTickerProviderStateMixin {
  bool _voiceEnabled = true;
  bool _duaPlaying = false;
  int _duaIndex = 0;
  int _speed = 0;
  bool _speedingAlert = false;
  late AnimationController _alertCtrl;
  late Animation<double> _alertAnim;

  final _speedLimit = 120;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    _alertCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500))..repeat(reverse: true);
    _alertAnim = Tween<double>(begin: 1.0, end: 1.1).animate(CurvedAnimation(parent: _alertCtrl, curve: Curves.easeInOut));
    _simulateSpeed();
  }

  void _simulateSpeed() {
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        _speed = (_speed + 15) % 140;
        _speedingAlert = _speed > _speedLimit;
      });
      _simulateSpeed();
    });
  }

  @override
  void dispose() {
    _alertCtrl.dispose();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  void _nextDua(List<DuaModel> duas) {
    setState(() => _duaIndex = (_duaIndex + 1) % duas.length.clamp(1, 999));
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final isAr = ref.watch(settingsProvider).locale.languageCode == 'ar';
        final roadDuas = ref.watch(duaProvider).where((d) => d.category == 'road').toList();
        final currentDua = roadDuas.isNotEmpty ? roadDuas[_duaIndex % roadDuas.length] : null;

        return Directionality(
          textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
          child: Scaffold(
            backgroundColor: const Color(0xFF07100D),
            body: SafeArea(
              child: Column(
                children: [
                  _SafetyAppBar(isAr: isAr, voiceEnabled: _voiceEnabled, onToggleVoice: () => setState(() => _voiceEnabled = !_voiceEnabled), onClose: () => Navigator.pop(context)),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(children: [
                        const SizedBox(height: 16),
                        _SpeedGauge(speed: _speed, limit: _speedLimit, isAr: isAr, alertAnim: _alertAnim, isAlerting: _speedingAlert),
                        const SizedBox(height: 24),
                        if (_speedingAlert) _SpeedAlert(isAr: isAr),
                        _DirectionCard(isAr: isAr),
                        const SizedBox(height: 16),
                        _TripStatsRow(isAr: isAr),
                        const SizedBox(height: 20),
                        if (currentDua != null) _DuaWidget(
                          dua: currentDua, isAr: isAr,
                          isPlaying: _duaPlaying,
                          onToggle: () => setState(() => _duaPlaying = !_duaPlaying),
                          onNext: () => _nextDua(roadDuas),
                        ),
                        const SizedBox(height: 20),
                        _BigButtonsRow(isAr: isAr),
                        const SizedBox(height: 20),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SafetyAppBar extends StatelessWidget {
  final bool isAr, voiceEnabled;
  final VoidCallback onToggleVoice, onClose;
  const _SafetyAppBar({required this.isAr, required this.voiceEnabled, required this.onToggleVoice, required this.onClose});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      GestureDetector(
        onTap: onClose,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.close_rounded, color: Colors.white70, size: 22),
        ),
      ),
      Column(children: [
        const Icon(Icons.shield_rounded, color: AppColors.primaryLight, size: 18),
        Text(isAr ? 'وضع القيادة الآمن' : 'Safety Mode',
            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
      ]),
      GestureDetector(
        onTap: onToggleVoice,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: voiceEnabled ? AppColors.primary.withOpacity(0.3) : Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(voiceEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
              color: voiceEnabled ? AppColors.primaryLight : Colors.white54, size: 22),
        ),
      ),
    ]),
  );
}

class _SpeedGauge extends StatelessWidget {
  final int speed, limit; final bool isAr, isAlerting;
  final Animation<double> alertAnim;
  const _SpeedGauge({required this.speed, required this.limit, required this.isAr, required this.alertAnim, required this.isAlerting});

  Color get _speedColor {
    if (speed > limit) return AppColors.error;
    if (speed > limit * 0.8) return AppColors.warning;
    return AppColors.primaryLight;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: alertAnim,
      builder: (ctx, _) => Transform.scale(
        scale: isAlerting ? alertAnim.value : 1.0,
        child: Container(
          width: 200, height: 200,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: _speedColor.withOpacity(0.4), width: 3),
            gradient: RadialGradient(colors: [_speedColor.withOpacity(0.1), Colors.transparent]),
            boxShadow: [BoxShadow(color: _speedColor.withOpacity(0.3), blurRadius: 30, spreadRadius: 5)],
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('$speed', style: TextStyle(color: _speedColor, fontSize: 72, fontWeight: FontWeight.w200, height: 1)),
            Text(isAr ? 'كم/ساعة' : 'km/h', style: const TextStyle(color: Colors.white60, fontSize: 14)),
            if (isAlerting) ...[
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(color: AppColors.error.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
                child: Text(isAr ? '⚠️ تجاوزت الحد' : '⚠️ Speeding',
                    style: const TextStyle(color: AppColors.error, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}

class _SpeedAlert extends StatelessWidget {
  final bool isAr;
  const _SpeedAlert({required this.isAr});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    decoration: BoxDecoration(color: AppColors.error.withOpacity(0.15), borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.error.withOpacity(0.5))),
    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.speed_rounded, color: AppColors.error, size: 20), const SizedBox(width: 8),
      Text(isAr ? 'تجاوزت الحد المسموح به! قلّل السرعة.' : 'You exceeded the speed limit! Slow down.',
          style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.w700, fontSize: 13)),
    ]),
  );
}

class _DirectionCard extends StatelessWidget {
  final bool isAr;
  const _DirectionCard({required this.isAr});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.15), borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.primary.withOpacity(0.3))),
    child: Row(children: [
      Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.25), shape: BoxShape.circle),
        child: const Icon(Icons.turn_right_rounded, color: Colors.white, size: 36)),
      const SizedBox(width: 16),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(isAr ? 'انعطف يميناً' : 'Turn Right', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 20)),
        Text(isAr ? 'بعد 300 متر على طريق الملك فهد' : 'In 300m on King Fahad Rd', style: const TextStyle(color: Colors.white70, fontSize: 13)),
      ])),
    ]),
  );
}

class _TripStatsRow extends StatelessWidget {
  final bool isAr;
  const _TripStatsRow({required this.isAr});
  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: _StatBox(isAr ? 'المتبقي' : 'Remaining', '8.3 km', AppColors.primaryLight, Icons.route_rounded)),
    const SizedBox(width: 10),
    Expanded(child: _StatBox(isAr ? 'وقت الوصول' : 'ETA', '14:45', AppColors.secondary, Icons.schedule_rounded)),
    const SizedBox(width: 10),
    Expanded(child: _StatBox(isAr ? 'الحد' : 'Limit', '120', AppColors.warning, Icons.speed_rounded)),
  ]);
}

class _StatBox extends StatelessWidget {
  final String label, value; final Color color; final IconData icon;
  const _StatBox(this.label, this.value, this.color, this.icon);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(14), border: Border.all(color: color.withOpacity(0.25))),
    child: Column(children: [
      Icon(icon, color: color, size: 18), const SizedBox(height: 4),
      Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 16)),
      Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10), textAlign: TextAlign.center),
    ]),
  );
}

class _DuaWidget extends StatelessWidget {
  final DuaModel dua; final bool isAr, isPlaying;
  final VoidCallback onToggle, onNext;
  const _DuaWidget({required this.dua, required this.isAr, required this.isPlaying, required this.onToggle, required this.onNext});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(color: AppColors.secondary.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.secondary.withOpacity(0.3))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: AppColors.secondary.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
          child: const Icon(Icons.menu_book_rounded, color: AppColors.secondaryLight, size: 18)),
        const SizedBox(width: 10),
        Text(isAr ? 'أذكار الطريق' : 'Road Dhikr', style: const TextStyle(color: AppColors.secondaryLight, fontWeight: FontWeight.w700, fontSize: 15)),
        const Spacer(),
        GestureDetector(onTap: onNext,
          child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: AppColors.secondary.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(isAr ? 'التالي' : 'Next', style: const TextStyle(color: AppColors.secondaryLight, fontSize: 12)),
              const SizedBox(width: 4),
              const Icon(Icons.skip_next_rounded, color: AppColors.secondaryLight, size: 18),
            ]))),
      ]),
      const SizedBox(height: 14),
      Text(dua.arabic, textDirection: TextDirection.rtl, textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontSize: 16, height: 2.0, fontWeight: FontWeight.w500)),
      const SizedBox(height: 14),
      GestureDetector(onTap: onToggle,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(color: isPlaying ? AppColors.secondary : AppColors.secondary.withOpacity(0.2), borderRadius: BorderRadius.circular(14)),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white, size: 24),
            const SizedBox(width: 8),
            Text(isAr ? (isPlaying ? 'إيقاف الصوت' : 'تشغيل الصوت') : (isPlaying ? 'Stop Audio' : 'Play Audio'),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
          ]),
        )),
    ]),
  );
}

class _BigButtonsRow extends StatelessWidget {
  final bool isAr;
  const _BigButtonsRow({required this.isAr});
  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: _BigBtn(Icons.call_rounded, isAr ? 'اتصال' : 'Call', AppColors.success, () {})),
    const SizedBox(width: 12),
    Expanded(child: _BigBtn(Icons.explore_rounded, isAr ? 'القبلة' : 'Qibla', AppColors.secondary, () {})),
    const SizedBox(width: 12),
    Expanded(child: _BigBtn(Icons.local_hospital_rounded, isAr ? 'طوارئ' : 'SOS', AppColors.error, () {
      showDialog(context: context, builder: (_) => AlertDialog(
        title: Text(isAr ? 'طوارئ' : 'Emergency'),
        content: Text(isAr ? 'هل تريد الاتصال بالطوارئ؟' : 'Call emergency services?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(isAr ? 'إلغاء' : 'Cancel')),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context), child: Text(isAr ? 'اتصال' : 'Call')),
        ],
      ));
    })),
  ]);
}

class _BigBtn extends StatelessWidget {
  final IconData icon; final String label; final Color color; final VoidCallback onTap;
  const _BigBtn(this.icon, this.label, this.color, this.onTap);
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(18), border: Border.all(color: color.withOpacity(0.4), width: 1.5)),
      child: Column(children: [Icon(icon, color: color, size: 34), const SizedBox(height: 6), Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 14))]),
    ),
  );
}
