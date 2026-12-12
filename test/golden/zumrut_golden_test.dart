// Zümrüt temasının ekran görüntüleri.
//
// goldens/zumrut_*.png dosyaları, temalar eklenmeden ÖNCEKİ uygulamadan
// (feature/haberler) alındı. Bu test, Zümrüt'ün o günden beri bir piksel
// bile değişmediğini kontrol eder. Bilerek bir görünüm değişikliği
// yaptıysan görüntüleri şu komutla yenile:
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

  for (final ekran in goruntuEkranlari) {
    testWidgets('Zümrüt: ${ekran.ad}', skip: linuxDegilse != null, (
      tester,
    ) async {
      await ekraniKarsilastir(
        tester,
        ekran,
        uygulamaTemasi(),
        'goldens/zumrut_${ekran.ad}.png',
      );
    });
  }
}
