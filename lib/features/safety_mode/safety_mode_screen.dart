import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/providers/settings_provider.dart';

class SafetyModeScreen extends ConsumerStatefulWidget {
  const SafetyModeScreen({super.key});

  @override
  ConsumerState<SafetyModeScreen> createState() => _SafetyModeScreenState();
}

class _SafetyModeScreenState extends ConsumerState<SafetyModeScreen> {
  bool _voiceEnabled = true;
  bool _duaPlaying = false;
  int _speed = 0;

  @override
  Widget build(BuildContext context) {
    final isAr = ref.watch(settingsProvider).locale.languageCode == 'ar';
    final isDark = ref.watch(settingsProvider).themeMode == ThemeMode.dark;

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: isDark ? const Color(0xFF0A1A14) : const Color(0xFF0D2A1F),
        body: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close_rounded,
                          color: Colors.white70, size: 28),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      isAr ? 'وضع القيادة الآمن' : 'Safety Mode',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        _voiceEnabled
                            ? Icons.volume_up_rounded
                            : Icons.volume_off_rounded,
                        color:
                            _voiceEnabled ? AppColors.primaryLight : Colors.white38,
                        size: 28,
                      ),
                      onPressed: () =>
                          setState(() => _voiceEnabled = !_voiceEnabled),
                    ),
                  ],
                ),
              ),
              // Speed display
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Speed circle
                    Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primaryLight.withOpacity(0.3),
                          width: 3,
                        ),
                        gradient: RadialGradient(
                          colors: [
                            AppColors.primary.withOpacity(0.2),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$_speed',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 72,
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                          Text(
                            isAr ? 'كم/ساعة' : 'km/h',
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                    // Direction
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: AppColors.primaryLight.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.turn_right_rounded,
                              color: Colors.white, size: 28),
                          const SizedBox(width: 10),
                          Text(
                            isAr ? 'انعطف يميناً بعد 200 م' : 'Turn right in 200m',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isAr ? 'الوجهة: 12.5 كم' : 'Destination: 12.5 km',
                      style: const TextStyle(
                          color: Colors.white54, fontSize: 14),
                    ),
                  ],
                ),
              ),
              // Action buttons
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Dua player
                    _DuaPlayerCard(
                      isAr: isAr,
                      isPlaying: _duaPlaying,
                      onToggle: () =>
                          setState(() => _duaPlaying = !_duaPlaying),
                    ),
                    const SizedBox(height: 16),
                    // Big action buttons
                    Row(
                      children: [
                        Expanded(
                          child: _BigButton(
                            icon: Icons.phone_rounded,
                            label: isAr ? 'اتصال' : 'Call',
                            color: AppColors.success,
                            onTap: () {},
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _BigButton(
                            icon: Icons.explore_rounded,
                            label: isAr ? 'القبلة' : 'Qibla',
                            color: AppColors.secondary,
                            onTap: () {},
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _BigButton(
                            icon: Icons.local_hospital_rounded,
                            label: isAr ? 'طوارئ' : 'SOS',
                            color: AppColors.error,
                            onTap: () {},
                          ),
                        ),
                      ],
                    ),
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

class _DuaPlayerCard extends StatelessWidget {
  final bool isAr;
  final bool isPlaying;
  final VoidCallback onToggle;

  const _DuaPlayerCard(
      {required this.isAr,
      required this.isPlaying,
      required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.secondary.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.secondary.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onToggle,
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary.withOpacity(0.2),
                border: Border.all(
                    color: AppColors.secondary.withOpacity(0.5), width: 2),
              ),
              child: Icon(
                isPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                color: AppColors.secondaryLight,
                size: 28,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAr ? 'أذكار الطريق' : 'Road Dhikr',
                  style: const TextStyle(
                    color: AppColors.secondaryLight,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 13),
                  textDirection: TextDirection.rtl,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BigButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _BigButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.4), width: 1.5),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
