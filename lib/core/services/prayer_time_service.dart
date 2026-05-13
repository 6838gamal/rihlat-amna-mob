import 'dart:math' as math;

class PrayerTimes {
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;
  final DateTime date;

  const PrayerTimes({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.date,
  });

  String get nextPrayerName {
    final now = DateTime.now();
    if (now.isBefore(fajr)) return 'الفجر';
    if (now.isBefore(sunrise)) return 'الشروق';
    if (now.isBefore(dhuhr)) return 'الظهر';
    if (now.isBefore(asr)) return 'العصر';
    if (now.isBefore(maghrib)) return 'المغرب';
    if (now.isBefore(isha)) return 'العشاء';
    return 'الفجر';
  }

  String get nextPrayerNameEn {
    final now = DateTime.now();
    if (now.isBefore(fajr)) return 'Fajr';
    if (now.isBefore(sunrise)) return 'Sunrise';
    if (now.isBefore(dhuhr)) return 'Dhuhr';
    if (now.isBefore(asr)) return 'Asr';
    if (now.isBefore(maghrib)) return 'Maghrib';
    if (now.isBefore(isha)) return 'Isha';
    return 'Fajr';
  }

  DateTime get nextPrayerTime {
    final now = DateTime.now();
    if (now.isBefore(fajr)) return fajr;
    if (now.isBefore(sunrise)) return sunrise;
    if (now.isBefore(dhuhr)) return dhuhr;
    if (now.isBefore(asr)) return asr;
    if (now.isBefore(maghrib)) return maghrib;
    if (now.isBefore(isha)) return isha;
    return fajr.add(const Duration(days: 1));
  }

  Duration get timeToNextPrayer {
    return nextPrayerTime.difference(DateTime.now());
  }

  List<PrayerEntry> get allPrayers => [
    PrayerEntry('الفجر', 'Fajr', fajr),
    PrayerEntry('الشروق', 'Sunrise', sunrise),
    PrayerEntry('الظهر', 'Dhuhr', dhuhr),
    PrayerEntry('العصر', 'Asr', asr),
    PrayerEntry('المغرب', 'Maghrib', maghrib),
    PrayerEntry('العشاء', 'Isha', isha),
  ];
}

class PrayerEntry {
  final String nameAr;
  final String nameEn;
  final DateTime time;

  const PrayerEntry(this.nameAr, this.nameEn, this.time);

  bool get isCurrent {
    final now = DateTime.now();
    return now.hour == time.hour && now.minute == time.minute;
  }

  bool get isPassed {
    return DateTime.now().isAfter(time);
  }

  String get formattedTime {
    final h = time.hour > 12 ? time.hour - 12 : time.hour == 0 ? 12 : time.hour;
    final m = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $period';
  }
}

class PrayerTimeService {
  static const double _calcMethodAngle = 18.5; // Muslim World League

  static PrayerTimes calculate({
    required double latitude,
    required double longitude,
    DateTime? date,
  }) {
    final d = date ?? DateTime.now();
    final jd = _julianDate(d.year, d.month, d.day);

    final sunDec = _sunDeclination(jd);
    final eqTime = _equationOfTime(jd);
    final transitTime = (720 - 4 * longitude - eqTime) / 60;

    final fajrAngle = _calcMethodAngle;
    final ishaAngle = _calcMethodAngle;
    final asrFactor = 1.0; // Shafi'i

    final sunAlt = -50.0 / 60.0;
    final cosLat = math.cos(latitude * math.pi / 180);
    final sinLat = math.sin(latitude * math.pi / 180);
    final cosDec = math.cos(sunDec * math.pi / 180);
    final sinDec = math.sin(sunDec * math.pi / 180);

    double _hourAngle(double angle) {
      final cosA = (math.sin(angle * math.pi / 180) - sinLat * sinDec) /
          (cosLat * cosDec);
      if (cosA.abs() > 1) return 0;
      return math.acos(cosA) * 180 / math.pi / 15;
    }

    double _asrHourAngle() {
      final alt = math.atan(1.0 / (asrFactor + math.tan((latitude - sunDec).abs() * math.pi / 180)));
      final cosA = (math.sin(alt) - sinLat * sinDec) / (cosLat * cosDec);
      if (cosA.abs() > 1) return 0;
      return math.acos(cosA) * 180 / math.pi / 15;
    }

    final sunriseHA = _hourAngle(sunAlt);
    final fajrHA = _hourAngle(-fajrAngle);
    final ishaHA = _hourAngle(-ishaAngle);
    final asrHA = _asrHourAngle();

    DateTime toTime(double hours) {
      final totalMinutes = (hours * 60).round();
      final h = totalMinutes ~/ 60;
      final m = totalMinutes % 60;
      return DateTime(d.year, d.month, d.day, h.clamp(0, 23), m.clamp(0, 59));
    }

    final dhuhrH = transitTime;
    final fajrH = dhuhrH - fajrHA;
    final sunriseH = dhuhrH - sunriseHA;
    final asrH = dhuhrH + asrHA;
    final maghribH = dhuhrH + sunriseHA;
    final ishaH = dhuhrH + ishaHA;

    return PrayerTimes(
      fajr: toTime(fajrH),
      sunrise: toTime(sunriseH),
      dhuhr: toTime(dhuhrH),
      asr: toTime(asrH),
      maghrib: toTime(maghribH),
      isha: toTime(ishaH),
      date: d,
    );
  }

  static double _julianDate(int year, int month, int day) {
    if (month <= 2) {
      year -= 1;
      month += 12;
    }
    final a = (year / 100).floor();
    final b = 2 - a + (a / 4).floor();
    return (365.25 * (year + 4716)).floor() +
        (30.6001 * (month + 1)).floor() +
        day +
        b -
        1524.5;
  }

  static double _sunDeclination(double jd) {
    final d = jd - 2451545.0;
    final g = 357.529 + 0.98560028 * d;
    final q = 280.459 + 0.98564736 * d;
    final l = q + 1.915 * math.sin(g * math.pi / 180) +
        0.020 * math.sin(2 * g * math.pi / 180);
    final e = 23.439 - 0.00000036 * d;
    return math.asin(math.sin(e * math.pi / 180) * math.sin(l * math.pi / 180)) *
        180 /
        math.pi;
  }

  static double _equationOfTime(double jd) {
    final d = jd - 2451545.0;
    final g = 357.529 + 0.98560028 * d;
    final q = 280.459 + 0.98564736 * d;
    final l = q + 1.915 * math.sin(g * math.pi / 180) +
        0.020 * math.sin(2 * g * math.pi / 180);
    final e = 23.439 - 0.00000036 * d;
    final ra = math.atan2(
          math.cos(e * math.pi / 180) * math.sin(l * math.pi / 180),
          math.cos(l * math.pi / 180)) *
        180 /
        math.pi /
        15;
    return q / 15 - ra.remainder(24);
  }

  static double qiblaDirection(double latitude, double longitude) {
    const meccaLat = 21.3891;
    const meccaLon = 39.8579;

    final lat1 = latitude * math.pi / 180;
    final lat2 = meccaLat * math.pi / 180;
    final dLon = (meccaLon - longitude) * math.pi / 180;

    final y = math.sin(dLon) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLon);

    var bearing = math.atan2(y, x) * 180 / math.pi;
    return (bearing + 360) % 360;
  }
}
