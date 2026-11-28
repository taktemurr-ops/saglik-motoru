// Bağımsız QA test vektörleri (28.11.2026): formüller elle hesaplandı.
// Bu değerler tanı değildir; yalnız formülün doğru uygulandığını sınar.
import 'package:flutter_test/flutter_test.dart';
import 'package:saglik_motoru/src/logic.dart';

void main() {
  test('VKİ ve DSÖ sınıfı', () {
    expect(bmi(70, 175), closeTo(22.857, 0.001));
    expect(bmiClass(18.49), 0);
    expect(bmiClass(18.5), 1);
    expect(bmiClass(24.99), 1);
    expect(bmiClass(25), 2);
    expect(bmiClass(30), 3);
    expect(bmi(0, 175), 0);
    expect(bmi(70, 0), 0);
  });

  test('Mifflin-St Jeor ve günlük enerji', () {
    expect(bmr(kg: 70, cm: 175, age: 30, male: true), closeTo(1648.75, 1e-9));
    expect(bmr(kg: 60, cm: 165, age: 30, male: false), closeTo(1320.25, 1e-9));
    expect(tdee(kg: 70, cm: 175, age: 30, male: true, activity: 2), closeTo(1648.75 * 1.55, 1e-9));
    // Hedef asla güvenli tabanın altına inmez.
    expect(calorieGoal(1400, -1, false).kcal, 1200);
    expect(calorieGoal(1400, -1, false).clamped, isTrue);
  });

  test('su hedefi, adım, tempo', () {
    expect(waterGoalMl(70), 2250); // 70×33 = 2310 → 250'ye yuvarlı
    expect(waterGoalMl(30), 1500);
    expect(waterGoalMl(150), 4000);
    expect(stepsKm(10000, 175), closeTo(7.245, 1e-9));
    expect(pace(300, 1000), '5:00');
    expect(pace(3596, 10000), '6:00'); // 359,6 sn/km → 6:00 (5:00 değil)
    expect(pace(1799, 5000), '6:00');
    expect(pace(299, 1000), '4:59');
  });

  test('acil numaralar', () {
    expect(emergencyNumber('AE'), '999'); // 997 BAE'de itfaiyedir
    expect(emergencyNumber('SA'), '997');
    expect(emergencyNumber('GB'), '999');
    expect(emergencyNumber('JP'), '119');
    expect(emergencyNumber('XX'), '112');
  });

  test('kafein yarılanma', () {
    final t0 = DateTime(2026, 11, 28, 8);
    expect(caffeineAt([(t0, 200)], DateTime(2026, 11, 28, 13)), closeTo(100, 1e-9));
    expect(caffeineAt([(t0, 200)], DateTime(2026, 11, 28, 18)), closeTo(50, 1e-9));
  });

  test('uyku süresi gece yarısını aşar; seri yaz saatinde kopmaz', () {
    expect(sleepMinutes(23 * 60, 7 * 60), 480);
    expect(sleepMinutes(1 * 60, 9 * 60), 480);
    expect(streak(['2026-03-28', '2026-03-29', '2026-03-30'], DateTime(2026, 3, 30, 12)), 3);
    expect(streak(['2026-10-24', '2026-10-25', '2026-10-26'], DateTime(2026, 10, 26, 12)), 3);
  });

  test('Epley 1RM ve kan şekeri birimi', () {
    expect(oneRepMax(100, 10), closeTo(133.333, 0.001));
    expect(mgdlToMmol(90), closeTo(5.0, 1e-9));
    expect(haversine(41.0082, 28.9784, 39.9334, 32.8597), closeTo(350000, 5000)); // İstanbul–Ankara ~350 km
  });
}
