import 'package:flutter_test/flutter_test.dart';
import 'package:saglik_motoru/saglik_motoru.dart';
import 'package:saglik_motoru/src/tx.dart';

void main() {
  test('sağlık uygulaması adımları: gün başına büyük olan, toplanmaz', () {
    final m = mergeSteps({'2026-11-28': 5000, '2026-11-29': 1200}, {'2026-11-28': 4800, '2026-11-29': 3000, '2026-11-27': 7000});
    expect(m, {'2026-11-28': 5000, '2026-11-29': 3000, '2026-11-27': 7000});
  });

  test('etiketler 33 dilde, tıbbi iddia yok uyarısı', () {
    for (final k in ['hs_import', 'hs_consent', 'hs_done', 'hs_none']) {
      expect(kSaglikL[k]!.length, 33, reason: k);
    }
  });
}
