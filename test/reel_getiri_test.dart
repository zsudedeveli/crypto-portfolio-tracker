// Reel getiri ve analiz hesaplamalarının birim testleri.
import 'package:asap/models/piyasa.dart';
import 'package:asap/models/varlik.dart';
import 'package:asap/providers/analiz_providerlari.dart';
import 'package:asap/services/portfoy_servisi.dart';
import 'package:asap/utils/portfoy_hesaplama.dart';
import 'package:asap/utils/reel_getiri.dart';
import 'package:asap/widgets/dagilim_grafigi.dart';
import 'package:flutter_test/flutter_test.dart';

Varlik _v(
  String sembol,
  double adet,
  double alis, {
  DateTime? tarih,
  VarlikTuru tur = VarlikTuru.kripto,
}) => Varlik(
  id: sembol,
  sembol: sembol,
  tur: tur,
  adet: adet,
  alisFiyati: alis,
  islemTarihi: tarih,
);

// Ocak 100, Şubat 110, Mart 120 (eskiden yeniye).
final _tufe = [
  GrafikNoktasi(DateTime(2026, 1), 100),
  GrafikNoktasi(DateTime(2026, 2), 110),
  GrafikNoktasi(DateTime(2026, 3), 120),
];

void main() {
  group('reelGetiri (Fisher)', () {
    test('%30 getiri, %20 enflasyon -> yaklaşık %8,33 reel', () {
      expect(reelGetiri(0.30, 0.20), closeTo(0.08333, 1e-4));
    });

    test('getiri enflasyonun altındaysa reel getiri eksidir', () {
      expect(reelGetiri(0.10, 0.20), lessThan(0));
    });

    test('enflasyon yoksa reel getiri nominale eşittir', () {
      expect(reelGetiri(0.15, 0), closeTo(0.15, 1e-12));
    });
  });

  group('donemEnflasyonu', () {
    test('alış ayından son aya TÜFE değişimi', () {
      expect(donemEnflasyonu(_tufe, DateTime(2026, 1, 20)), closeTo(0.2, 1e-9));
    });

    test('son açıklanan ayda ya da sonra alındıysa 0', () {
      expect(donemEnflasyonu(_tufe, DateTime(2026, 3, 5)), 0);
      expect(donemEnflasyonu(_tufe, DateTime(2026, 6, 1)), 0);
    });

    test('veri öncesi bir ay ya da boş liste: hesaplanamaz', () {
      expect(donemEnflasyonu(_tufe, DateTime(2025, 12, 1)), isNull);
      expect(donemEnflasyonu(const [], DateTime(2026, 1, 1)), isNull);
    });
  });

  group('ReelGetiriOzeti', () {
    test('portföy reel getirisi maliyet ağırlıklıdır', () {
      // A: 100 ₺ maliyet, Ocak alışı (enf. %20), değeri 130 -> reel %8,33
      // B: 100 ₺ maliyet, Şubat alışı (enf. ~%9,09), değeri 100 -> reel eksi
      final ozet = PortfoyOzeti.olustur(
        [
          _v('A', 1, 100, tarih: DateTime(2026, 1, 10)),
          _v('B', 1, 100, tarih: DateTime(2026, 2, 10)),
        ],
        {'kripto:A': 130, 'kripto:B': 100},
      );
      final r = ReelGetiriOzeti.olustur(ozet, _tufe);
      expect(r.varliklar.length, 2);
      expect(r.varliklar[0].reelYuzde, closeTo(8.333, 1e-3));
      expect(
        r.varliklar[1].reelYuzde,
        closeTo((100 / 109.0909 - 1) * 100, 1e-2),
      );
      // Toplam: değer 230, enflasyonlu maliyet 120 + 109,09 = 229,09
      expect(r.nominalYuzde, closeTo(15, 1e-9));
      expect(r.reelYuzde, closeTo((230 / 229.0909 - 1) * 100, 1e-2));
      expect(r.sonTufeAyi, DateTime(2026, 3));
    });

    test('tarihi ya da fiyatı olmayan varlık dışarıda kalır', () {
      final ozet = PortfoyOzeti.olustur(
        [
          _v('A', 1, 100, tarih: DateTime(2026, 1, 10)),
          _v('T', 1, 100),
          _v('F', 1, 100, tarih: DateTime(2026, 1, 10)),
        ],
        {'kripto:A': 120, 'kripto:T': 120},
      );
      final r = ReelGetiriOzeti.olustur(ozet, _tufe);
      expect(r.varliklar.map((v) => v.durum.varlik.sembol), ['A']);
      expect(r.hesaplanamayan, 2);
      expect(r.reelYuzde, closeTo(0, 1e-9)); // %20 getiri, %20 enflasyon
    });
  });

  test('türe göre dağılım birleştirir ve sıralar', () {
    final ozet = PortfoyOzeti.olustur(
      [
        _v('BTC', 1, 10),
        _v('ETH', 1, 10),
        _v('THYAO', 1, 50, tur: VarlikTuru.hisse),
      ],
      {'kripto:BTC': 10, 'kripto:ETH': 20, 'hisse:THYAO': 50},
    );
    final d = ozet.turDagilimi();
    expect(d.map((e) => e.key), [VarlikTuru.hisse, VarlikTuru.kripto]);
    expect(d.last.value, 30);
  });

  test('digerleriBirlestir küçük kalemleri "Diğer"de toplar', () {
    final liste = [for (var i = 6; i > 0; i--) MapEntry('S$i', i.toDouble())];
    final sonuc = digerleriBirlestir(liste, enFazla: 4);
    expect(sonuc.map((e) => e.key), ['S6', 'S5', 'S4', 'Diğer']);
    expect(sonuc.last.value, 3 + 2 + 1);
    expect(digerleriBirlestir(liste.take(3).toList()).length, 3);
  });

  group('günlük değer kaydı', () {
    test('gün anahtarı sıfırla doldurulur', () {
      expect(gunAnahtari(DateTime(2026, 3, 7)), '2026-03-07');
    });

    test('kayıtlar sıralanır, bozuklar atlanır', () {
      final n = degerGecmisiniCoz([
        {'tarih': '2026-03-08', 'deger': 120},
        {'tarih': 'bozuk', 'deger': 1},
        {'tarih': '2026-03-07', 'deger': 100.5},
        {'tarih': '2026-03-09'},
      ]);
      expect(n.map((e) => e.fiyat), [100.5, 120]);
    });

    test('fiyatı eksik portföy kaydedilmez', () {
      final tam = PortfoyOzeti.olustur([_v('A', 1, 10)], {'kripto:A': 12});
      final eksik = PortfoyOzeti.olustur([_v('A', 1, 10)], {});
      expect(gunlukKayitUygun(tam), isTrue);
      expect(gunlukKayitUygun(eksik), isFalse);
      expect(gunlukKayitUygun(PortfoyOzeti.olustur([], {})), isFalse);
    });
  });
}
