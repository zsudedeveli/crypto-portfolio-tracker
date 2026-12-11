// TCMB EVDS ve EODHD istemcilerinin testleri. İnternete çıkmaz; sahte
// HTTP istemcisi ve sahte telefon deposu kullanır.
import 'dart:convert';

import 'package:asap/models/piyasa.dart';
import 'package:asap/screens/gecmis_detay_ekrani.dart';
import 'package:asap/services/eodhd_servisi.dart';
import 'package:asap/services/evds_servisi.dart';
import 'package:asap/services/piyasa_servisi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('EVDS', () {
    test('yanıt çözülür, boş (tatil) günleri atlanır', () {
      final n = evdsYanitiniCoz({
        'items': [
          {'Tarih': '02-12-2026', 'TP_DK_USD_A': '34.51'},
          {'Tarih': '01-12-2026', 'TP_DK_USD_A': '34.40'},
          {'Tarih': '30-11-2026', 'TP_DK_USD_A': null},
        ],
      }, 'TP.DK.USD.A');
      expect(n.map((e) => e.fiyat), [34.40, 34.51]); // eskiden yeniye
      expect(n.last.zaman, DateTime(2026, 12, 2));
    });

    test('aylık tarih biçimi de okunur', () {
      expect(evdsTarihiCoz('2026-11'), DateTime(2026, 11));
      expect(evdsTarihiCoz('2026-1'), DateTime(2026, 1));
      expect(evdsTarihiCoz('bozuk'), isNull);
    });

    test('anahtar "key" başlığında gider, adreste görünmez', () async {
      late http.Request giden;
      final servis = EvdsServisi(
        anahtar: 'GIZLI',
        istemci: MockClient((istek) async {
          giden = istek;
          return http.Response(
            jsonEncode({
              'items': [
                {'Tarih': '02-12-2026', 'TP_DK_USD_A': '34.51'},
              ],
            }),
            200,
          );
        }),
      );
      final son = await servis.sonDeger('TP.DK.USD.A');
      expect(son!.fiyat, 34.51);
      expect(giden.headers['key'], 'GIZLI');
      expect(giden.url.toString(), isNot(contains('GIZLI')));
      expect(giden.url.toString(), contains('series=TP.DK.USD.A'));
    });

    test('anahtar yoksa açıklayıcı hata verir', () {
      expect(
        () => EvdsServisi(anahtar: '').sonDeger('TP.DK.USD.A'),
        throwsA(
          isA<PiyasaHatasi>().having((h) => h.mesaj, 'mesaj', contains('.env')),
        ),
      );
    });

    test('403 anahtar reddi Türkçe mesaja çevrilir', () {
      final servis = EvdsServisi(
        anahtar: 'x',
        istemci: MockClient((_) async => http.Response('', 403)),
      );
      expect(
        () => servis.sonDeger('TP.DK.USD.A'),
        throwsA(
          isA<PiyasaHatasi>().having(
            (h) => h.mesaj,
            'mesaj',
            contains('reddedildi'),
          ),
        ),
      );
    });
  });

  group('EODHD', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('yanıt çözülür ve aynı gün ikinci istek atılmaz', () async {
      var istekSayisi = 0;
      final servis = EodhdServisi(
        anahtar: 'x',
        istemci: MockClient((istek) async {
          istekSayisi++;
          expect(istek.url.path, '/api/eod/THYAO.IS');
          return http.Response(
            jsonEncode([
              {'date': '2026-12-09', 'close': 300},
              {'date': '2026-12-10', 'close': 312.5},
            ]),
            200,
          );
        }),
      );
      expect(await servis.sonKapanis('thyao'), 312.5);
      expect(await servis.sonKapanis('THYAO'), 312.5);
      expect(istekSayisi, 1);
    });

    test('günlük hak dolunca anlaşılır mesaj', () {
      final servis = EodhdServisi(
        anahtar: 'x',
        istemci: MockClient((_) async => http.Response('', 402)),
      );
      expect(
        () => servis.sonKapanis('ASELS'),
        throwsA(
          isA<PiyasaHatasi>().having((h) => h.mesaj, 'mesaj', contains('20')),
        ),
      );
    });
  });

  test('araligaGoreSuz son noktaya göre geriye süzer', () {
    final hepsi = [
      for (var i = 0; i < 400; i++)
        GrafikNoktasi(DateTime(2026).add(Duration(days: i)), i.toDouble()),
    ];
    final yedi = araligaGoreSuz(hepsi, GrafikAraligi.yediGun);
    expect(yedi.length, 8); // son gün dahil
    expect(yedi.last.fiyat, 399);
  });
}
