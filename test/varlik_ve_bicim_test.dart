// Firestore verisini okuma, biçimlendirme ve form doğrulama testleri.
import 'package:asap/models/varlik.dart';
import 'package:asap/utils/bicim.dart';
import 'package:asap/utils/dogrulama.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Varlik.haritadan', () {
    test('int gelen sayılar çökmeden double olur (eski çökme nedeni)', () {
      final v = Varlik.haritadan('1', {
        'sembol': 'btc',
        'adet': 2,
        'alisFiyati': 100,
        'eklemeTarihi': '2026-01-15T10:00:00.000',
      });
      expect(v.sembol, 'BTC');
      expect(v.adet, 2.0);
      expect(v.alisFiyati, 100.0);
      expect(v.tur, VarlikTuru.kripto); // eski kayıtta tür yok
      expect(v.islemTarihi, DateTime(2026, 1, 15, 10));
    });

    test('eksik ya da bozuk alanlarda varsayılan kullanılır', () {
      final v = Varlik.haritadan('2', {'adet': 'abc', 'tur': 'hisse'});
      expect(v.sembol, '');
      expect(v.adet, 0);
      expect(v.tur, VarlikTuru.hisse);
      expect(v.islemTarihi, isNull);
    });

    test('haritaya() ve haritadan() birbirini tutar', () {
      final ilk = Varlik(
        id: 'x',
        sembol: 'THYAO',
        tur: VarlikTuru.hisse,
        adet: 1.5,
        alisFiyati: 250.75,
        islemTarihi: DateTime(2026, 3, 1),
      );
      final ikinci = Varlik.haritadan('x', ilk.haritaya());
      expect(ikinci.sembol, ilk.sembol);
      expect(ikinci.tur, ilk.tur);
      expect(ikinci.adet, ilk.adet);
      expect(ikinci.alisFiyati, ilk.alisFiyati);
      expect(ikinci.islemTarihi, ilk.islemTarihi);
    });
  });

  group('biçimlendirme', () {
    test('tlFormat Türk usulü yazar', () {
      expect(tlFormat(12345.6), '₺12.346');
      expect(tlFormat(12.5), '₺12,50');
      expect(tlFormat(-1500), '-₺1.500');
      expect(tlFormat(null), '—');
    });

    test('yuzdeFormat ok ve virgül kullanır', () {
      expect(yuzdeFormat(3.254), '▲ %3,25');
      expect(yuzdeFormat(-1), '▼ %1,00');
    });

    test('kullaniciSayisi virgülü kabul eder', () {
      expect(kullaniciSayisi('1,5'), 1.5);
      expect(kullaniciSayisi(' 2 '), 2);
      expect(kullaniciSayisi('abc'), isNull);
      expect(kullaniciSayisi(''), isNull);
    });

    test('adetYazi ve tarihYazi', () {
      expect(adetYazi(2), '2');
      expect(adetYazi(0.5), '0,5');
      expect(tarihYazi(DateTime(2026, 12, 1)), '01.12.2026');
    });
  });

  group('doğrulama', () {
    test('sembol', () {
      expect(sembolDogrula('BTC'), isNull);
      expect(sembolDogrula(''), isNotNull);
      expect(sembolDogrula('BT C'), isNotNull);
      expect(sembolDogrula('ABCDEFGHIJK'), isNotNull);
    });

    test('pozitif sayı', () {
      expect(pozitifSayiDogrula('1,5'), isNull);
      expect(pozitifSayiDogrula('0'), isNotNull);
      expect(pozitifSayiDogrula('-3'), isNotNull);
      expect(pozitifSayiDogrula('yazı'), isNotNull);
    });
  });
}
