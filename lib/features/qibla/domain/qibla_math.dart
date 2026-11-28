import 'dart:math' as math;

/// Sacred geographical coordinates of the Holy Ka'bah in Makkah Al-Mukarramah.
class KaabaCoordinates {
  KaabaCoordinates._();

  static const double latitude = 21.422487;
  static const double longitude = 39.826206;
}

/// Pure mathematical utilities for Qibla azimuth, Great-Circle distance,
/// angular smoothing, and navigation diagnostics.
class QiblaMath {
  QiblaMath._();

  /// Earth radius in kilometers (WGS-84 mean radius).
  static const double earthRadiusKm = 6371.0;

  /// Earth radius in statute miles.
  static const double earthRadiusMiles = 3958.8;

  /// Calculates the Great-Circle distance (Haversine formula) between
  /// the given user location and the Holy Ka'bah in kilometers.
  static double distanceToKaabaKm(double latitude, double longitude) {
    return _haversineDistance(
      latitude,
      longitude,
      KaabaCoordinates.latitude,
      KaabaCoordinates.longitude,
      earthRadiusKm,
    );
  }

  /// Calculates the Great-Circle distance in statute miles.
  static double distanceToKaabaMiles(double latitude, double longitude) {
    return _haversineDistance(
      latitude,
      longitude,
      KaabaCoordinates.latitude,
      KaabaCoordinates.longitude,
      earthRadiusMiles,
    );
  }

  /// Calculates the forward azimuth / bearing from user's coordinates to the Ka'bah
  /// in degrees [0, 360) relative to True North.
  static double qiblaBearing(double latitude, double longitude) {
    final phi1 = _degreesToRadians(latitude);
    final phi2 = _degreesToRadians(KaabaCoordinates.latitude);
    final deltaLambda = _degreesToRadians(KaabaCoordinates.longitude - longitude);

    final y = math.sin(deltaLambda) * math.cos(phi2);
    final x = math.cos(phi1) * math.sin(phi2) -
        math.sin(phi1) * math.cos(phi2) * math.cos(deltaLambda);

    final initialBearingRad = math.atan2(y, x);
    final initialBearingDeg = _radiansToDegrees(initialBearingRad);

    return normalizeAngle(initialBearingDeg);
  }

  /// Normalizes any angle in degrees to the [0, 360) range.
  static double normalizeAngle(double degrees) {
    return ((degrees % 360) + 360) % 360;
  }

  /// Calculates the shortest angular difference between two angles in degrees.
  /// Result is in range [-180, 180].
  static double shortestAngleDelta(double from, double to) {
    var delta = (to - from) % 360;
    if (delta > 180) delta -= 360;
    if (delta < -180) delta += 360;
    return delta;
  }

  /// Smoothly interpolates an angle from [current] to [target] by [factor] (0.0 to 1.0),
  /// correctly wrapping around the 0° / 360° discontinuity.
  /// Eliminates compass jitter while retaining responsive motion.
  static double lerpAngle(double current, double target, double factor) {
    final delta = shortestAngleDelta(current, target);
    return normalizeAngle(current + delta * factor.clamp(0.0, 1.0));
  }

  /// Converts an angle in degrees [0, 360) to a 16-point cardinal compass string (e.g. N, NNE, NE).
  static String cardinalDirection(double degrees) {
    const cardinals = [
      'N',
      'NNE',
      'NE',
      'ENE',
      'E',
      'ESE',
      'SE',
      'SSE',
      'S',
      'SSW',
      'SW',
      'WSW',
      'W',
      'WNW',
      'NW',
      'NNW',
    ];
    final normalized = normalizeAngle(degrees);
    final index = ((normalized + 11.25) % 360 / 22.5).floor();
    return cardinals[index % 16];
  }

  /// Formats a distance in kilometers into a clean, human-readable string with comma separators.
  /// (e.g., 3542.4 -> "3,542 km")
  static String formatDistanceKm(double km) {
    final rounded = km.round();
    final str = rounded.toString();
    final buffer = StringBuffer();
    final len = str.length;
    for (var i = 0; i < len; i++) {
      if (i > 0 && (len - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(str[i]);
    }
    return '${buffer.toString()} km';
  }

  static double _haversineDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
    double radius,
  ) {
    final dLat = _degreesToRadians(lat2 - lat1);
    final dLon = _degreesToRadians(lon2 - lon1);

    final phi1 = _degreesToRadians(lat1);
    final phi2 = _degreesToRadians(lat2);

    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.sin(dLon / 2) * math.sin(dLon / 2) * math.cos(phi1) * math.cos(phi2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return radius * c;
  }

  static double _degreesToRadians(double degrees) => degrees * math.pi / 180.0;
  static double _radiansToDegrees(double radians) => radians * 180.0 / math.pi;
}

