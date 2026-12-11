// Piyasa ekranının widget testi: sahte verilerle liste, hata ve uyarı.
import 'package:asap/models/piyasa.dart';
import 'package:asap/providers/piyasa_providerlari.dart';
import 'package:asap/providers/portfoy_providerlari.dart';
import 'package:asap/screens/piyasa_ekrani.dart';
import 'package:asap/services/piyasa_servisi.dart';
import 'package:asap/utils/portfoy_hesaplama.dart';
import 'package:asap/widgets/ortak.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _ekran(Future<List<PiyasaVarligi>> Function() fiyatlar) => ProviderScope(
  overrides: [
    piyasaFiyatlariProvider.overrideWith((ref) => fiyatlar()),
    favorilerProvider.overrideWith((ref) => Stream.value(const [])),
    portfoyOzetiProvider.overrideWith((ref) async => const PortfoyOzeti([])),
  ],
  child: const MaterialApp(home: Scaffold(body: PiyasaEkrani())),
);

void main() {
  testWidgets('fiyat listesi ve uyarı görünür', (tester) async {
    await tester.pumpWidget(
      _ekran(
        () async => const [
          PiyasaVarligi(
            sembol: 'BTC',
            fiyat: 3500000,
            yuzde24s: 2.5,
            yuksek24s: 3600000,
            dusuk24s: 3400000,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('BTC/TRY'), findsOneWidget);
    expect(find.text('₺3.500.000'), findsOneWidget);
    expect(find.text('24s ▲ %2,50'), findsOneWidget);
    expect(find.text('Popüler kripto paralar'), findsOneWidget);
    expect(find.text(TavsiyeNotu.metin), findsOneWidget);
  });

  testWidgets('internet yoksa çevrimdışı mesajı gösterilir', (tester) async {
    await tester.pumpWidget(
      _ekran(
        () async => throw const PiyasaHatasi(
          'İnternet bağlantısı yok.',
          internetYok: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('İnternet bağlantısı yok.'), findsOneWidget);
    expect(find.byIcon(Icons.wifi_off), findsOneWidget);
    expect(find.text('Tekrar dene'), findsOneWidget);
  });
}
