import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import '../../core/services/prayer_time_service.dart';

class PrayerState {
  final PrayerTimes? times;
  final bool isLoading;
  final String? error;
  final double latitude;
  final double longitude;
  final String cityName;

  const PrayerState({
    this.times,
    this.isLoading = false,
    this.error,
    this.latitude = 24.7136,
    this.longitude = 46.6753,
    this.cityName = 'الرياض',
  });

  PrayerState copyWith({
    PrayerTimes? times,
    bool? isLoading,
    String? error,
    double? latitude,
    double? longitude,
    String? cityName,
  }) {
    return PrayerState(
      times: times ?? this.times,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      cityName: cityName ?? this.cityName,
    );
  }
}

class PrayerNotifier extends StateNotifier<PrayerState> {
  Timer? _timer;

  PrayerNotifier() : super(const PrayerState()) {
    _loadPrayers();
    _startTimer();
  }

  void _loadPrayers() {
    state = state.copyWith(isLoading: true);
    try {
      final times = PrayerTimeService.calculate(
        latitude: state.latitude,
        longitude: state.longitude,
      );
      state = state.copyWith(times: times, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) state = state.copyWith(); // trigger rebuild for countdown
    });
  }

  void updateLocation(double lat, double lon, String city) {
    state = state.copyWith(latitude: lat, longitude: lon, cityName: city);
    _loadPrayers();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final prayerProvider =
    StateNotifierProvider<PrayerNotifier, PrayerState>((ref) {
  return PrayerNotifier();
});
