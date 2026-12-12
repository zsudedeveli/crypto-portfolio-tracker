// Para birimi gösterimi, profil okuma ve ayarlar ekranının testleri.
import 'package:asap/metinler/gizlilik_metni.dart';
import 'package:asap/providers/ayarlar_providerlari.dart';
import 'package:asap/providers/portfoy_providerlari.dart';
import 'package:asap/screens/ayarlar_ekrani.dart';
import 'package:asap/services/hesap_servisi.dart';
import 'package:asap/utils/bicim.dart';
import 'package:asap/utils/para_birimi.dart';
import 'package:asap/widgets/ortak.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ParaBicimi', () {
    test('varsayılan Türk lirası', () {
      expect(ParaBicimi.tl(1234.5), '₺1.235');
      expect(ParaBicimi.tl(null), '—');
    });

    test('dolar seçiliyse kura bölünür', () {
      const b = ParaBicimi(ParaBirimi.usd, 40);
      expect(b(400), '\$10,00');
      expect(b(-80000), '-\$2.000');
    });

    test('kur yoksa ₺ gösterilir ve eksik işaretlenir', () {
      const b = ParaBicimi(ParaBirimi.usd, null);
      expect(b.kurEksik, isTrue);
      expect(b(10), tlFormat(10));
    });

    test('kayıtlı ad bilinmiyorsa Türk lirası', () {
      expect(ParaBirimi.adindan('usd'), ParaBirimi.usd);
      expect(ParaBirimi.adindan('bozuk'), ParaBirimi.tl);
      expect(ParaBirimi.adindan(null), ParaBirimi.tl);
    });
  });

  test('Profil eksik ya da yanlış tipte alanlarda çökmez', () {
    final p = Profil.haritadan({
      'ad': 'Ada',
      'soyad': 5,
      'bildirimler': 'evet',
    });
    expect(p.adSoyad, 'Ada');
    expect(p.bildirimler, isFalse);
    expect(Profil.haritadan(null).adSoyad, '');
  });

  test('gizlilik metni uyarıyı ve hakları içerir', () {
    final hepsi = gizlilikBolumleri.map((b) => b.$2).join(' ');
    expect(hepsi, contains(TavsiyeNotu.metin));
    expect(
      gizlilikBolumleri.map((b) => b.$1),
      contains('Hakların (KVKK m. 11)'),
    );
  });

  testWidgets('ayarlar ekranı: para birimi seçilir, uyarı görünür', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          kullaniciProvider.overrideWith((ref) => Stream.value(null)),
          profilProvider.overrideWith(
            (ref) => Stream.value(const Profil(ad: 'Ada', soyad: 'Yılmaz')),
          ),
          usdKurProvider.overrideWith((ref) async => 40),
        ],
        child: const MaterialApp(home: AyarlarEkrani()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ada Yılmaz'), findsOneWidget);

    // Tema seçenekleri eklendiği için para birimi ekranın altında kalıyor.
    await tester.ensureVisible(find.text(ParaBirimi.usd.etiket));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ParaBirimi.usd.etiket));
    await tester.pumpAndSettle();
    final depo = await SharedPreferences.getInstance();
    expect(depo.getString('paraBirimi'), 'usd');

    await tester.drag(find.byType(ListView), const Offset(0, -1500));
    await tester.pumpAndSettle();
    expect(find.text('Hesabımı sil'), findsOneWidget);
    expect(find.text(TavsiyeNotu.metin), findsOneWidget);
  });
}
