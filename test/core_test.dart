import 'package:flutter_test/flutter_test.dart';
import 'package:ummah_app/core/geo.dart';
import 'package:ummah_app/data/models.dart';

PrayerDay _day(DateTime date, Map<Prayer, String> times, {double offset = 5}) => PrayerDay(
      date: date,
      times: times,
      hijri: const HijriDate(day: 1, month: 9, year: 1447),
      utcOffsetHours: offset,
    );

const _sampleTimes = {
  Prayer.fajr: '04:30',
  Prayer.sunrise: '06:00',
  Prayer.dhuhr: '12:30',
  Prayer.asr: '16:00',
  Prayer.maghrib: '20:00',
  Prayer.isha: '21:30',
};

void main() {
  group('geo', () {
    test('азимут на Каабу из Стерлитамака ≈ 207°', () {
      expect(qiblaBearing(53.6333, 55.9500), closeTo(207.2, 0.5));
    });

    test('расстояние Москва — Санкт-Петербург ≈ 633 км', () {
      final m = haversineMeters(55.7558, 37.6173, 59.9343, 30.3351);
      expect(m / 1000, closeTo(633, 2));
    });

    test('angleDelta корректно переходит через 360°', () {
      expect(angleDelta(10, 350), closeTo(20, 1e-9));
      expect(angleDelta(350, 10), closeTo(-20, 1e-9));
    });

    test('CircularSmoother не разворачивает стрелку при переходе через север', () {
      final s = CircularSmoother(0.15);
      s.add(359);
      double last = 0;
      for (var i = 0; i < 10; i++) {
        last = s.add(1);
      }
      final distanceFromNorth = last > 180 ? 360 - last : last;
      expect(distanceFromNorth, lessThan(2));
    });

    test('formatDistance', () {
      expect(formatDistance(430), '430 м');
      expect(formatDistance(2340), '2.3 км');
    });
  });

  group('prayer times', () {
    test('instantOf переводит местное время в UTC по поясу места', () {
      final day = _day(DateTime(2026, 6, 1), _sampleTimes, offset: 5);
      expect(day.instantOf(Prayer.fajr), DateTime.utc(2026, 5, 31, 23, 30));
    });

    test('nextPrayerAfter пропускает восход', () {
      final day = _day(DateTime(2026, 6, 1), _sampleTimes, offset: 0);
      final next = nextPrayerAfter(DateTime.utc(2026, 6, 1, 6, 30), day, null);
      expect(next?.prayer, Prayer.dhuhr);
    });

    test('после иши следующий — фаджр завтрашнего дня', () {
      final today = _day(DateTime(2026, 6, 1), _sampleTimes, offset: 0);
      final tomorrow = _day(DateTime(2026, 6, 2), _sampleTimes, offset: 0);
      final next = nextPrayerAfter(DateTime.utc(2026, 6, 1, 22), today, tomorrow);
      expect(next?.prayer, Prayer.fajr);
      expect(next?.at, DateTime.utc(2026, 6, 2, 4, 30));
    });

    test('tuneParam соответствует порядку aladhan', () {
      const s = PrayerCalcSettings(
        method: CalcMethod.russia,
        school: 1,
        tune: {Prayer.fajr: 2, Prayer.dhuhr: 1, Prayer.asr: 0, Prayer.maghrib: -3, Prayer.isha: 4},
      );
      expect(s.tuneParam, '0,2,0,1,0,-3,4,0');
    });

    test('CalcMethod.fromId: 14 — ДУМ России, 4 — Умм аль-Кура', () {
      expect(CalcMethod.fromId(14), CalcMethod.russia);
      expect(CalcMethod.fromId(4), CalcMethod.ummAlQura);
      expect(CalcMethod.fromId(999), CalcMethod.russia);
    });

    test('PrayerDay сохраняется и восстанавливается из JSON', () {
      final day = _day(DateTime(2026, 6, 1), _sampleTimes);
      final restored = PrayerDay.fromJson(day.toJson());
      expect(restored.times[Prayer.isha], '21:30');
      expect(restored.hijri.formatted, day.hijri.formatted);
    });
  });
}
