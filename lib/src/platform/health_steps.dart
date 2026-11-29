/// Health Connect (Android) / HealthKit (iOS) adım okuma: yalnız OKUMA,
/// yalnız STEPS, kullanıcı düğmeye basıp onaylayınca. Hiçbir şey yazılmaz.
/// Merkezde izin beyanı yoksa (HEALTH_SYNC=0) düğme görünmez.
library;

import 'package:flutter/foundation.dart';
import 'package:health/health.dart';

/// Derlemede açık mı (merkez manifest/entitlement eklediyse 1).
const bool kHealthSync = bool.fromEnvironment('HEALTH_SYNC', defaultValue: true);

bool get healthSupported =>
    kHealthSync && !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

/// Gün anahtarına göre birleştirme: aynı gün için büyük olan alınır
/// (telefon sayacı ile sağlık uygulaması aynı adımları sayar; toplanmaz).
Map<String, Object?> mergeSteps(Map<String, Object?> days, Map<String, int> imported) {
  final out = Map<String, Object?>.from(days);
  imported.forEach((d, v) {
    final cur = (out[d] as num?)?.toInt() ?? 0;
    if (v > cur) out[d] = v;
  });
  return out;
}

/// Son [days] günün adımlarını okur ('yyyy-aa-gg' → adım); izin yoksa null.
Future<Map<String, int>?> readHealthSteps(String Function(DateTime) dayKey, {int days = 7}) async {
  if (!healthSupported) return null;
  try {
    final h = Health();
    await h.configure();
    if (defaultTargetPlatform == TargetPlatform.android &&
        await h.getHealthConnectSdkStatus() != HealthConnectSdkStatus.sdkAvailable) {
      return null;
    }
    const types = [HealthDataType.STEPS];
    final ok = await h.requestAuthorization(types, permissions: const [HealthDataAccess.READ]);
    if (!ok) return null;
    final now = DateTime.now();
    final out = <String, int>{};
    for (var i = days - 1; i >= 0; i--) {
      final start = DateTime(now.year, now.month, now.day - i);
      final end = i == 0 ? now : DateTime(start.year, start.month, start.day + 1);
      final n = await h.getTotalStepsInInterval(start, end);
      if (n != null && n > 0) out[dayKey(start)] = n;
    }
    return out;
  } catch (_) {
    return null;
  }
}
