import 'dart:math' as math;

class RouteInfo {
  final String id;
  final String nameAr;
  final String nameEn;
  final double distanceKm;
  final int durationMinutes;
  final String trafficLevel; // low, medium, high
  final double fuelEstimateLiters;
  final int score;
  final bool isRecommended;
  final List<String> highlights;
  final RouteType type;

  const RouteInfo({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.distanceKm,
    required this.durationMinutes,
    required this.trafficLevel,
    required this.fuelEstimateLiters,
    required this.score,
    required this.isRecommended,
    required this.highlights,
    required this.type,
  });

  String get durationText {
    if (durationMinutes < 60) return '${durationMinutes}د';
    final h = durationMinutes ~/ 60;
    final m = durationMinutes % 60;
    return m > 0 ? '${h}س ${m}د' : '${h}س';
  }

  String get durationTextEn {
    if (durationMinutes < 60) return '${durationMinutes}m';
    final h = durationMinutes ~/ 60;
    final m = durationMinutes % 60;
    return m > 0 ? '${h}h ${m}m' : '${h}h';
  }

  String get distanceText => '${distanceKm.toStringAsFixed(1)} كم';
  String get distanceTextEn => '${distanceKm.toStringAsFixed(1)} km';

  String get trafficAr {
    switch (trafficLevel) {
      case 'low': return 'حركة خفيفة';
      case 'medium': return 'حركة متوسطة';
      case 'high': return 'ازدحام شديد';
      default: return 'غير محدد';
    }
  }

  String get trafficEn {
    switch (trafficLevel) {
      case 'low': return 'Light traffic';
      case 'medium': return 'Moderate traffic';
      case 'high': return 'Heavy traffic';
      default: return 'Unknown';
    }
  }
}

enum RouteType { fastest, shortest, safest, economic }

class RouteService {
  static List<RouteInfo> generateRoutes({
    required String from,
    required String to,
    double baseDist = 50.0,
  }) {
    final rng = math.Random(from.hashCode + to.hashCode);
    final baseTime = (baseDist / 80 * 60).round();

    return [
      RouteInfo(
        id: 'fastest',
        nameAr: 'الأسرع',
        nameEn: 'Fastest',
        distanceKm: baseDist * 1.15,
        durationMinutes: baseTime,
        trafficLevel: 'medium',
        fuelEstimateLiters: baseDist * 0.09,
        score: 92,
        isRecommended: true,
        highlights: ['طريق سريع', 'منخفض الازدحام', 'رادارات قليلة'],
        type: RouteType.fastest,
      ),
      RouteInfo(
        id: 'shortest',
        nameAr: 'الأقصر',
        nameEn: 'Shortest',
        distanceKm: baseDist,
        durationMinutes: (baseTime * 1.2).round(),
        trafficLevel: 'high',
        fuelEstimateLiters: baseDist * 0.08,
        score: 75,
        isRecommended: false,
        highlights: ['أقل مسافة', 'ازدحام متوقع', 'طرق داخلية'],
        type: RouteType.shortest,
      ),
      RouteInfo(
        id: 'safest',
        nameAr: 'الأكثر أماناً',
        nameEn: 'Safest',
        distanceKm: baseDist * 1.2,
        durationMinutes: (baseTime * 1.1).round(),
        trafficLevel: 'low',
        fuelEstimateLiters: baseDist * 0.1,
        score: 88,
        isRecommended: false,
        highlights: ['طرق رئيسية', 'إنارة جيدة', 'خدمات متاحة'],
        type: RouteType.safest,
      ),
      RouteInfo(
        id: 'economic',
        nameAr: 'الأقل استهلاكاً',
        nameEn: 'Economic',
        distanceKm: baseDist * 1.05,
        durationMinutes: (baseTime * 1.05).round(),
        trafficLevel: 'low',
        fuelEstimateLiters: baseDist * 0.07,
        score: 83,
        isRecommended: false,
        highlights: ['وفورات الوقود', 'سرعة ثابتة', 'طريق ممهد'],
        type: RouteType.economic,
      ),
    ];
  }
}
