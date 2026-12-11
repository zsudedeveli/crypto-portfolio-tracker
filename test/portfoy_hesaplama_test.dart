// Kâr/zarar ve portföy özeti hesaplamalarının birim testleri.
// Çalıştırmak için: flutter test
import 'package:asap/models/varlik.dart';
import 'package:asap/utils/portfoy_hesaplama.dart';
import 'package:flutter_test/flutter_test.dart';

Varlik _varlik(String sembol, double adet, double alis) => Varlik(
  id: sembol,
  sembol: sembol,
  tur: VarlikTuru.kripto,
  adet: adet,
  alisFiyati: alis,
);

void main() {
  group('VarlikDurumu', () {
    test('kâr durumunda ₺ ve % doğru hesaplanır', () {
      // 2 adet, 100₺'den alındı, şimdi 150₺: maliyet 200, değer 300.
      final d = VarlikDurumu(_varlik('BTC', 2, 100), 150);
      expect(d.toplamMaliyet, 200);
      expect(d.toplamDeger, 300);
      expect(d.karZarar, 100);
      expect(d.karZararYuzde, closeTo(50, 1e-9));
    });

    test('zarar durumunda sonuç negatif olur', () {
      final d = VarlikDurumu(_varlik('ETH', 4, 50), 40);
      expect(d.karZarar, -40);
      expect(d.karZararYuzde, closeTo(-20, 1e-9));
    });

    test('fiyat alınamazsa değer maliyete eşit, kâr/zarar 0 olur', () {
      final d = VarlikDurumu(_varlik('XYZ', 3, 10), null);
      expect(d.fiyatVar, isFalse);
      expect(d.toplamDeger, 30);
      expect(d.karZarar, 0);
      expect(d.karZararYuzde, 0);
    });
  });

  group('PortfoyOzeti', () {
    final liste = [
      _varlik('BTC', 1, 1000), // maliyet 1000
      _varlik('ETH', 10, 50), // maliyet 500
      _varlik('XYZ', 5, 20), // maliyet 100, fiyat yok
    ];
    final ozet = PortfoyOzeti.olustur(liste, {
      'kripto:BTC': 1200.0, // +200
      'kripto:ETH': 40.0, // -100
      'kripto:XYZ': null,
    });

    test('toplam değer, maliyet ve kâr/zarar', () {
      expect(ozet.toplamDeger, 1200 + 400 + 100);
      expect(ozet.toplamMaliyet, 1600);
      expect(ozet.toplamKarZarar, 100);
    });

    test('toplam yüzde yalnızca fiyatı olan varlıkların maliyetine göre', () {
      // 100 / (1000 + 500) = %6,67
      expect(ozet.toplamKarZararYuzde, closeTo(6.6667, 1e-3));
      expect(ozet.eksikFiyatVar, isTrue);
    });

    test('ağırlıkların toplamı %100', () {
      final toplam = ozet.varliklar.fold(
        0.0,
        (t, v) => t + ozet.agirlikYuzde(v),
      );
      expect(toplam, closeTo(100, 1e-9));
      expect(ozet.agirlikYuzde(ozet.varliklar.first), closeTo(70.588, 1e-3));
    });

    test('dağılım aynı sembolleri birleştirir ve büyükten küçüğe sıralar', () {
      final o = PortfoyOzeti.olustur(
        [_varlik('BTC', 1, 10), _varlik('ETH', 1, 30), _varlik('BTC', 1, 10)],
        {'kripto:BTC': 10.0, 'kripto:ETH': 30.0},
      );
      final d = o.dagilim();
      expect(d.map((e) => e.key), ['ETH', 'BTC']);
      expect(d.last.value, 20);
    });

    test('getiri sıralaması en çok kazandıranla başlar', () {
      final sirali = ozet.getiriSirali().map((v) => v.varlik.sembol);
      expect(sirali, ['BTC', 'ETH']);
    });

    test('boş portföyde bölme hatası olmaz', () {
      const bos = PortfoyOzeti([]);
      expect(bos.toplamDeger, 0);
      expect(bos.toplamKarZararYuzde, 0);
    });
  });
}
