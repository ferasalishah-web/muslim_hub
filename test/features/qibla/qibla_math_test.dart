import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_hub/features/qibla/domain/qibla_math.dart';

void main() {
  group('QiblaMath', () {
    test('calculates accurate distance to Kaaba for known locations', () {
      // Islamabad / Sarai Alamgir (approx 33° N, 73° E) to Makkah (21.42° N, 39.82° E)
      // Distance is approximately ~3,500 - 3,600 km.
      final distKm = QiblaMath.distanceToKaabaKm(32.89, 73.76);
      expect(distKm, greaterThan(3400));
      expect(distKm, lessThan(3700));

      // Kaaba to itself should be ~0 km
      final distSelf = QiblaMath.distanceToKaabaKm(
        KaabaCoordinates.latitude,
        KaabaCoordinates.longitude,
      );
      expect(distSelf, lessThan(0.01));
    });

    test('calculates accurate bearing to Kaaba', () {
      // From Pakistan (Sarai Alamgir), Qibla is roughly West-Southwest (~255° to 260°)
      final bearing = QiblaMath.qiblaBearing(32.89, 73.76);
      expect(bearing, greaterThan(250));
      expect(bearing, lessThan(265));
    });

    test('normalizeAngle correctly wraps around 360', () {
      expect(QiblaMath.normalizeAngle(0), 0);
      expect(QiblaMath.normalizeAngle(360), 0);
      expect(QiblaMath.normalizeAngle(370), 10);
      expect(QiblaMath.normalizeAngle(-10), 350);
      expect(QiblaMath.normalizeAngle(-370), 350);
    });

    test('shortestAngleDelta handles 0/360 wrap around', () {
      expect(QiblaMath.shortestAngleDelta(350, 10), 20);
      expect(QiblaMath.shortestAngleDelta(10, 350), -20);
      expect(QiblaMath.shortestAngleDelta(0, 180), 180);
      expect(QiblaMath.shortestAngleDelta(90, 100), 10);
    });

    test('lerpAngle smooths without jump across 0/360', () {
      final smoothed = QiblaMath.lerpAngle(350, 10, 0.5);
      expect(smoothed, 0); // halfway between 350 and 10 is 0/360
    });

    test('cardinalDirection identifies 16-point points correctly', () {
      expect(QiblaMath.cardinalDirection(0), 'N');
      expect(QiblaMath.cardinalDirection(359), 'N');
      expect(QiblaMath.cardinalDirection(90), 'E');
      expect(QiblaMath.cardinalDirection(180), 'S');
      expect(QiblaMath.cardinalDirection(270), 'W');
      expect(QiblaMath.cardinalDirection(45), 'NE');
    });

    test('formatDistanceKm formats numbers with thousand separators', () {
      expect(QiblaMath.formatDistanceKm(42), '42 km');
      expect(QiblaMath.formatDistanceKm(1234), '1,234 km');
      expect(QiblaMath.formatDistanceKm(12345), '12,345 km');
    });
  });
}

