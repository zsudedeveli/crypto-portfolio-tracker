// Tema seçimi: kaydedilip hatırlanması, uygulamaya uygulanması ve
// Açık/Koyu temalarda yazıların okunabilirliği.
import 'package:asap/app.dart';
import 'package:asap/providers/ayarlar_providerlari.dart';
import 'package:asap/providers/portfoy_providerlari.dart';
import 'package:asap/screens/ayarlar_ekrani.dart';
import 'package:asap/services/hesap_servisi.dart';
import 'package:asap/theme/app_renkleri.dart';
import 'package:asap/theme/app_tema.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// WCAG kontrast oranı (1 ile 21 arası).
double kontrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final acik = la > lb ? la : lb;
  final koyu = la > lb ? lb : la;
  return (acik + 0.05) / (koyu + 0.05);
}

AsapRenkleri _renkler(ThemeData t) => t.extension<AsapRenkleri>()!;

Widget _uygulama({TemaSecimi? ilk}) => ProviderScope(
  overrides: [
    kullaniciProvider.overrideWith((ref) => const Stream.empty()),
    if (ilk != null) ilkTemaProvider.overrideWithValue(ilk),
  ],
  child: const AsapUygulamasi(),
);

ThemeData _gecerliTema(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(CircularProgressIndicator)));

void main() {
  test('kayıtlı ad bilinmiyorsa Zümrüt', () {
    expect(TemaSecimi.adindan('koyu'), TemaSecimi.koyu);
    expect(TemaSecimi.adindan('bozuk'), TemaSecimi.zumrut);
    expect(TemaSecimi.adindan(null), TemaSecimi.zumrut);
  });

  test('varsayılan tema Zümrüt ve renkleri eskisiyle aynı', () {
    final r = _renkler(uygulamaTemasi());
    expect(r, same(AsapRenkleri.zumrut));
    expect(r.arkaPlan, const Color(0xFF064E3B));
    expect(r.vurgu, const Color(0xFFF5C518));
  });

  group('Açık ve Koyu temalarda okunabilirlik (WCAG)', () {
    for (final secim in [TemaSecimi.acik, TemaSecimi.koyu]) {
      final r = _renkler(uygulamaTemasi(secim));
      for (final zemin in {'arka plan': r.arkaPlan, 'kart': r.kart}.entries) {
        test('${secim.etiket}: ${zemin.key} üstünde yazılar', () {
          for (final yazi in {
            'başlık': r.baslik,
            'yazı': r.yazi,
            'soluk': r.soluk,
            'vurgu': r.vurgu,
            'kâr': r.kar,
            'zarar': r.zarar,
            'hata': r.hata,
          }.entries) {
            expect(
              kontrast(yazi.value, zemin.value),
              greaterThanOrEqualTo(4.5),
              reason: '${yazi.key} rengi',
            );
          }
          // İpucu yazıları için büyük yazı eşiği yeterli.
          expect(kontrast(r.cokSoluk, zemin.value), greaterThanOrEqualTo(3));
        });
      }
      test('${secim.etiket}: vurgu butonundaki yazı', () {
        expect(kontrast(r.vurguUstuYazi, r.vurgu), greaterThanOrEqualTo(4.5));
      });
      test('${secim.etiket}: zümrüt ve altın kullanılmıyor', () {
        final hepsi = [
          r.arkaPlan,
          r.kart,
          r.cerceve,
          r.vurgu,
          r.baslik,
          r.yazi,
          r.soluk,
          ...r.dilimler,
        ];
        for (final yasak in [
          AsapRenkleri.zumrut.arkaPlan,
          AsapRenkleri.zumrut.kart,
          AsapRenkleri.zumrut.vurgu,
        ]) {
          expect(hepsi, isNot(contains(yasak)));
        }
      });
    }
  });

  testWidgets('ilk açılışta Zümrüt kullanılır', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(_uygulama());
    expect(
      _renkler(_gecerliTema(tester)).arkaPlan,
      AsapRenkleri.zumrut.arkaPlan,
    );
  });

  testWidgets('kayıtlı tema uygulama açılınca hatırlanır', (tester) async {
    SharedPreferences.setMockInitialValues({'tema': 'acik'});
    expect(await TemaAyari.kayitliTema(), TemaSecimi.acik);

    await tester.pumpWidget(_uygulama(ilk: TemaSecimi.acik));
    expect(_renkler(_gecerliTema(tester)).arkaPlan, AsapRenkleri.acik.arkaPlan);
  });

  testWidgets('ilk tema verilmezse telefondan okunur', (tester) async {
    SharedPreferences.setMockInitialValues({'tema': 'koyu'});
    await tester.pumpWidget(_uygulama());
    await tester.pump();
    // Zümrüt'ten Koyu'ya geçiş animasyonu bitsin.
    await tester.pump(const Duration(seconds: 1));
    expect(_renkler(_gecerliTema(tester)).arkaPlan, AsapRenkleri.koyu.arkaPlan);
  });

  testWidgets('Sistem: telefon koyuysa Koyu, açıksa Açık', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(_uygulama(ilk: TemaSecimi.sistem));
    expect(_renkler(_gecerliTema(tester)).arkaPlan, AsapRenkleri.koyu.arkaPlan);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(_renkler(_gecerliTema(tester)).arkaPlan, AsapRenkleri.acik.arkaPlan);
  });

  testWidgets('Ayarlar: tema seçilir, kaydedilir ve ekran yeni renge geçer', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final kap = ProviderContainer(
      overrides: [
        kullaniciProvider.overrideWith((ref) => Stream.value(null)),
        profilProvider.overrideWith(
          (ref) => Stream.value(const Profil(ad: 'Ada')),
        ),
      ],
    );
    addTearDown(kap.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: kap,
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            theme: uygulamaTemasi(ref.watch(temaProvider)),
            home: const AyarlarEkrani(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final t in TemaSecimi.values) {
      expect(find.text(t.etiket), findsOneWidget);
    }
    Color zemin() =>
        tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor!;
    expect(zemin(), AsapRenkleri.zumrut.arkaPlan);

    await tester.tap(find.text('Koyu'));
    await tester.pumpAndSettle();
    expect(kap.read(temaProvider), TemaSecimi.koyu);
    expect(zemin(), AsapRenkleri.koyu.arkaPlan);
    final depo = await SharedPreferences.getInstance();
    expect(depo.getString('tema'), 'koyu');

    await tester.tap(find.text('Açık'));
    await tester.pumpAndSettle();
    expect(zemin(), AsapRenkleri.acik.arkaPlan);
    expect(depo.getString('tema'), 'acik');
  });
}
