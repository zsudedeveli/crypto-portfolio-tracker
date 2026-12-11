// Analiz ekranının widget testi: Firebase ve internet olmadan, sahte
// verilerle bölümlerin çizildiğini ve uyarının göründüğünü kontrol eder.
import 'package:asap/models/piyasa.dart';
import 'package:asap/models/varlik.dart';
import 'package:asap/providers/analiz_providerlari.dart';
import 'package:asap/providers/portfoy_providerlari.dart';
import 'package:asap/screens/analiz_ekrani.dart';
import 'package:asap/utils/portfoy_hesaplama.dart';
import 'package:asap/utils/reel_getiri.dart';
import 'package:asap/widgets/ortak.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _ozet = PortfoyOzeti.olustur(
  [
    Varlik(
      id: '1',
      sembol: 'BTC',
      tur: VarlikTuru.kripto,
      adet: 1,
      alisFiyati: 100,
      islemTarihi: DateTime(2026, 1, 5),
    ),
    Varlik(
      id: '2',
      sembol: 'THYAO',
      tur: VarlikTuru.hisse,
      adet: 1,
      alisFiyati: 100,
      islemTarihi: DateTime(2026, 1, 5),
    ),
  ],
  {'kripto:BTC': 130.0, 'hisse:THYAO': 90.0},
);

final _tufe = [
  GrafikNoktasi(DateTime(2026, 1), 100),
  GrafikNoktasi(DateTime(2026, 2), 120),
];

Widget _ekran(PortfoyOzeti ozet) => ProviderScope(
  overrides: [
    portfoyServisiProvider.overrideWithValue(null),
    portfoyOzetiProvider.overrideWith((ref) async => ozet),
    degerGecmisiProvider.overrideWith((ref) => Stream.value(const [])),
    reelGetiriProvider.overrideWith(
      (ref) async => ReelGetiriOzeti.olustur(ozet, _tufe),
    ),
  ],
  child: const MaterialApp(home: Scaffold(body: AnalizEkrani())),
);

void main() {
  testWidgets('dağılım, sıralama, reel getiri ve uyarı görünür', (
    tester,
  ) async {
    await tester.pumpWidget(_ekran(_ozet));
    await tester.pumpAndSettle();

    expect(find.text('Dağılım'), findsOneWidget);
    expect(find.text('En çok kazandıran'), findsOneWidget);
    expect(find.text('En çok kaybettiren'), findsOneWidget);
    expect(find.text('▲ %30,00'), findsOneWidget);
    // Nominal %10, enflasyon %20 -> reel yaklaşık −%8,3
    expect(find.text('%10,0'), findsOneWidget);
    expect(find.text('%20,0'), findsOneWidget);
    expect(find.text('%-8,3'), findsOneWidget);
    // Geçmiş henüz yokken açıklama gösterilir.
    expect(find.textContaining('Birkaç gün sonra'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -1500));
    await tester.pumpAndSettle();
    expect(find.text(TavsiyeNotu.metin), findsOneWidget);
  });

  testWidgets('boş portföyde yönlendirme gösterilir', (tester) async {
    await tester.pumpWidget(_ekran(const PortfoyOzeti([])));
    await tester.pumpAndSettle();
    expect(find.textContaining('önce Portföy sekmesinden'), findsOneWidget);
    expect(find.text(TavsiyeNotu.metin), findsOneWidget);
  });

  testWidgets('türe göre dağılıma geçilebilir', (tester) async {
    await tester.pumpWidget(_ekran(_ozet));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tür'));
    await tester.pumpAndSettle();
    expect(find.text('Hisse (BIST)'), findsOneWidget);
  });
}
