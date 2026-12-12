// Açık ve Koyu temaların ekran görüntüleri. Zümrüt'le aynı ekranlar,
// aynı sahte verilerle çizilir. Bir ekran bozulursa (yazı zeminle aynı
// renge düşerse, kart kaybolursa) bu görüntüler değişir.
//
// Görüntüleri bilerek değiştirdiysen yenile:
//
//   flutter test --update-goldens test/golden
import 'package:asap/theme/app_tema.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ekranlar.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await yaziTipleriniYukle();
    await sahteFirebaseKur();
  });

  for (final tema in [TemaSecimi.acik, TemaSecimi.koyu]) {
    for (final ekran in goruntuEkranlari) {
      testWidgets('${tema.etiket}: ${ekran.ad}', skip: linuxDegilse != null, (
        tester,
      ) async {
        await ekraniKarsilastir(
          tester,
          ekran,
          uygulamaTemasi(tema),
          'goldens/${tema.name}_${ekran.ad}.png',
        );
      });
    }
  }
}
