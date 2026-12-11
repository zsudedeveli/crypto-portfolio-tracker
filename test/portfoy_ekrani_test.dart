// Portföy ekranının widget testi. Firebase'e bağlanmadan, sahte bir
// portföy özetiyle ekranın doğru çizildiğini kontrol eder.
import 'package:asap/models/varlik.dart';
import 'package:asap/providers/portfoy_providerlari.dart';
import 'package:asap/screens/portfoy_ekrani.dart';
import 'package:asap/utils/portfoy_hesaplama.dart';
import 'package:asap/widgets/ortak.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _ekran(PortfoyOzeti ozet) => ProviderScope(
  overrides: [portfoyOzetiProvider.overrideWith((ref) async => ozet)],
  child: const MaterialApp(home: Scaffold(body: PortfolyoEkrani())),
);

void main() {
  testWidgets('boş portföyde yönlendirme ve uyarı görünür', (tester) async {
    await tester.pumpWidget(_ekran(const PortfoyOzeti([])));
    await tester.pumpAndSettle();
    expect(find.text('Henüz varlık eklemedin'), findsOneWidget);
    expect(find.text(TavsiyeNotu.metin), findsOneWidget);
  });

  testWidgets('varlık, toplam değer ve kâr yüzdesi gösterilir', (tester) async {
    final ozet = PortfoyOzeti.olustur(
      [
        const Varlik(
          id: '1',
          sembol: 'BTC',
          tur: VarlikTuru.kripto,
          adet: 2,
          alisFiyati: 100,
        ),
      ],
      {'kripto:BTC': 150.0},
    );
    await tester.pumpWidget(_ekran(ozet));
    await tester.pumpAndSettle();
    expect(find.text('BTC · Kripto'), findsOneWidget);
    expect(find.text('₺300,00'), findsWidgets); // toplam ve kart değeri
    expect(find.text('▲ %50,00'), findsOneWidget);
    expect(find.text(TavsiyeNotu.metin), findsOneWidget);
  });
}
