// Binance yanıtlarını ayrıştıran fonksiyonların ve servisin testleri.
// Gerçek internete çıkmaz; sahte (mock) HTTP istemcisi kullanır.
import 'dart:convert';

import 'package:asap/models/piyasa.dart';
import 'package:asap/services/piyasa_servisi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('trySembolleriniAyikla yalnızca ₺ çiftlerini alır', () {
    final s = trySembolleriniAyikla([
      {'symbol': 'BTCTRY', 'price': '1'},
      {'symbol': 'BTCUSDT', 'price': '1'},
      {'symbol': 'ETHTRY', 'price': '1'},
      {'symbol': 'TRY', 'price': '1'},
    ]);
    expect(s, ['BTC', 'ETH']);
  });

  test('piyasaVarligiCoz alanları okur, bozuk kaydı atlar', () {
    final v = piyasaVarligiCoz({
      'symbol': 'BTCTRY',
      'lastPrice': '3500000.5',
      'priceChangePercent': '-1.25',
      'highPrice': '3600000',
      'lowPrice': '3400000',
    })!;
    expect(v.sembol, 'BTC');
    expect(v.fiyat, 3500000.5);
    expect(v.yuzde24s, -1.25);
    expect(piyasaVarligiCoz({'symbol': 'BTCTRY', 'lastPrice': 'x'}), isNull);
    expect(piyasaVarligiCoz({'symbol': 'BTCUSDT', 'lastPrice': '1'}), isNull);
  });

  test('mumlariCoz kapanış fiyatını ve zamanı alır', () {
    final n = mumlariCoz([
      [1700000000000, '1', '2', '0.5', '1.5', '100'],
      ['bozuk'],
    ]);
    expect(n, hasLength(1));
    expect(n.first.fiyat, 1.5);
    expect(n.first.zaman.millisecondsSinceEpoch, 1700000000000);
  });

  test('₺ çifti yoksa USDT fiyatı USDT/TRY kuruyla çevrilir', () async {
    final istemci = MockClient((istek) async {
      final cift = istek.url.queryParameters['symbol'];
      return switch (cift) {
        'ABCUSDT' => http.Response(jsonEncode({'price': '2'}), 200),
        'USDTTRY' => http.Response(jsonEncode({'price': '40'}), 200),
        _ => http.Response('{"code":-1121}', 400),
      };
    });
    final servis = PiyasaServisi(istemci: istemci);
    expect(await servis.kriptoFiyati('abc'), 80);
  });

  test('topluFiyat kullanıcının sırasını korur', () async {
    final istemci = MockClient((istek) async {
      return http.Response(
        jsonEncode([
          {'symbol': 'ETHTRY', 'lastPrice': '100', 'priceChangePercent': '1'},
          {'symbol': 'BTCTRY', 'lastPrice': '200', 'priceChangePercent': '2'},
        ]),
        200,
      );
    });
    final liste = await PiyasaServisi(istemci: istemci)
        .topluFiyat(['BTC', 'ETH', 'YOK']);
    expect(liste.map((v) => v.sembol), ['BTC', 'ETH']);
  });

  test('sunucu hatası anlaşılır bir PiyasaHatasi olur', () async {
    final istemci = MockClient((_) async => http.Response('', 500));
    expect(
      () => PiyasaServisi(istemci: istemci).grafik('BTC', GrafikAraligi.birAy),
      throwsA(isA<PiyasaHatasi>()),
    );
  });
}
