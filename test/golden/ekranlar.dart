// Ekran görüntüsü (golden) testlerinin ortak parçaları: sahte veriler,
// yazı tipleri ve görüntüsü alınan ekranların listesi.
//
// Firebase'e ve internete bağlanmaz; her ekran sabit, uydurma verilerle
// çizilir. Böylece aynı kod her seferinde aynı görüntüyü üretir.
import 'dart:io';

import 'package:asap/models/duyuru.dart';
import 'package:asap/models/piyasa.dart';
import 'package:asap/models/varlik.dart';
import 'package:asap/providers/analiz_providerlari.dart';
import 'package:asap/providers/ayarlar_providerlari.dart';
import 'package:asap/providers/bist_providerlari.dart';
import 'package:asap/providers/haber_providerlari.dart';
import 'package:asap/providers/piyasa_providerlari.dart';
import 'package:asap/providers/portfoy_providerlari.dart';
import 'package:asap/screens/analiz_ekrani.dart';
import 'package:asap/screens/ana_ekran.dart';
import 'package:asap/screens/ayarlar_ekrani.dart';
import 'package:asap/screens/eposta_dogrulama_ekrani.dart';
import 'package:asap/screens/gecmis_detay_ekrani.dart';
import 'package:asap/screens/giris_ekrani.dart';
import 'package:asap/screens/gizlilik_ekrani.dart';
import 'package:asap/screens/haberler_ekrani.dart';
import 'package:asap/screens/kayit_ekrani.dart';
import 'package:asap/screens/piyasa_ekrani.dart';
import 'package:asap/screens/portfoy_ekrani.dart';
import 'package:asap/screens/varlik_detay_ekrani.dart';
import 'package:asap/services/auth_servisi.dart';
import 'package:asap/services/evds_seriler.dart';
import 'package:asap/services/hesap_servisi.dart';
import 'package:asap/services/piyasa_servisi.dart';
import 'package:asap/utils/portfoy_hesaplama.dart';
import 'package:asap/utils/reel_getiri.dart';
import 'package:asap/widgets/varlik_formu.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
// Firebase'in kendi test yardımcısı (firebase_core ile birlikte gelir).
// ignore: depend_on_referenced_packages
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Görüntü boyutu: telefon genişliği, uzun ekranlar sığsın diye uzun.
const ekranBoyutu = Size(390, 1400);

/// Altın görüntüler Linux'ta üretildi; yazı çizimi işletim sistemine göre
/// birkaç piksel değiştiği için başka sistemlerde bu testler atlanır.
final String? linuxDegilse = Platform.isLinux
    ? null
    : 'Ekran görüntüsü testleri yalnızca Linux\'ta çalışır.';

/// Flutter SDK'nın içindeki Roboto ve Material ikon yazı tiplerini yükler,
/// böylece görüntülerde yazılar kutu yerine gerçek harflerle çıkar.
Future<void> yaziTipleriniYukle() async {
  final flutterKoku = Platform.environment['FLUTTER_ROOT'];
  if (flutterKoku == null) return;
  final klasor = '$flutterKoku/bin/cache/artifacts/material_fonts';
  Future<void> yukle(String aile, List<String> dosyalar) async {
    final yukleyici = FontLoader(aile);
    for (final d in dosyalar) {
      final dosya = File('$klasor/$d');
      if (!dosya.existsSync()) return;
      final bayt = dosya.readAsBytesSync();
      yukleyici.addFont(Future.value(ByteData.view(bayt.buffer)));
    }
    await yukleyici.load();
  }

  await yukle('Roboto', [
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
  ]);
  await yukle('MaterialIcons', ['MaterialIcons-Regular.otf']);
}

/// AnaEkran FirebaseAuth'a doğrudan baktığı için sahte Firebase kurulur.
Future<void> sahteFirebaseKur() async {
  setupFirebaseCoreMocks();
  await Firebase.initializeApp();
}

final _gun = DateTime(2026, 12, 1);

final _ozet = PortfoyOzeti.olustur(
  [
    Varlik(
      id: '1',
      sembol: 'BTC',
      tur: VarlikTuru.kripto,
      adet: 0.05,
      alisFiyati: 2800000,
      islemTarihi: DateTime(2026, 3, 10),
    ),
    Varlik(
      id: '2',
      sembol: 'THYAO',
      tur: VarlikTuru.hisse,
      adet: 40,
      alisFiyati: 320,
      islemTarihi: DateTime(2026, 4, 2),
    ),
    Varlik(
      id: '3',
      sembol: 'USD',
      tur: VarlikTuru.doviz,
      adet: 500,
      alisFiyati: 38,
      islemTarihi: DateTime(2026, 5, 20),
    ),
    Varlik(
      id: '4',
      sembol: 'ETH',
      tur: VarlikTuru.kripto,
      adet: 0.6,
      alisFiyati: 160000,
      islemTarihi: DateTime(2026, 6, 1),
    ),
  ],
  {
    'kripto:BTC': 3500000.0,
    'hisse:THYAO': 290.0,
    'doviz:USD': 42.5,
    'kripto:ETH': 140000.0,
  },
);

List<GrafikNoktasi> _seri(double baslangic, List<double> carpanlar) => [
  for (var i = 0; i < carpanlar.length; i++)
    GrafikNoktasi(_gun.add(Duration(days: i)), baslangic * carpanlar[i]),
];

final _yukselen = _seri(100000, [
  1,
  1.02,
  0.99,
  1.04,
  1.06,
  1.03,
  1.08,
  1.1,
  1.07,
  1.12,
  1.15,
  1.13,
]);

final _dusen = _seri(9800, [
  1,
  0.98,
  0.99,
  0.96,
  0.95,
  0.97,
  0.93,
  0.92,
  0.94,
  0.9,
  0.89,
  0.9,
]);

const _fiyatlar = [
  PiyasaVarligi(
    sembol: 'BTC',
    fiyat: 3500000,
    yuzde24s: 2.5,
    yuksek24s: 3600000,
    dusuk24s: 3400000,
  ),
  PiyasaVarligi(
    sembol: 'ETH',
    fiyat: 140000,
    yuzde24s: -1.8,
    yuksek24s: 145000,
    dusuk24s: 138000,
  ),
  PiyasaVarligi(
    sembol: 'SOL',
    fiyat: 7800,
    yuzde24s: 4.2,
    yuksek24s: 7900,
    dusuk24s: 7300,
  ),
  PiyasaVarligi(
    sembol: 'XRP',
    fiyat: 95,
    yuzde24s: -0.4,
    yuksek24s: 97,
    dusuk24s: 93,
  ),
];

final _gostergeler = [
  GostergeDurumu(
    EvdsSerileri.bist100,
    GrafikNoktasi(_gun, 10450),
    GrafikNoktasi(_gun.subtract(const Duration(days: 1)), 10320),
  ),
  GostergeDurumu(
    EvdsSerileri.usd,
    GrafikNoktasi(_gun, 42.5),
    GrafikNoktasi(_gun.subtract(const Duration(days: 1)), 42.6),
  ),
  GostergeDurumu(
    EvdsSerileri.eur,
    GrafikNoktasi(_gun, 49.1),
    GrafikNoktasi(_gun.subtract(const Duration(days: 1)), 48.9),
  ),
  GostergeDurumu(EvdsSerileri.gbp, null, null),
  GostergeDurumu(
    EvdsSerileri.gramAltin,
    GrafikNoktasi(_gun, 5600),
    GrafikNoktasi(_gun.subtract(const Duration(days: 1)), 5550),
  ),
];

final _duyurular = [
  Duyuru(
    baslik: 'Para Politikası Kurulu Toplantı Özeti',
    baglanti: Uri.parse('https://www.tcmb.gov.tr/ornek1'),
    tarih: DateTime(2026, 11, 27),
    kategori: DuyuruKategorisi.ppk,
  ),
  Duyuru(
    baslik: 'Faiz Oranlarına İlişkin Basın Duyurusu',
    baglanti: Uri.parse('https://www.tcmb.gov.tr/ornek2'),
    tarih: DateTime(2026, 11, 20),
    kategori: DuyuruKategorisi.ppk,
  ),
  Duyuru(
    baslik: 'Rezerv Gelişmeleri Hakkında Basın Duyurusu',
    baglanti: Uri.parse('https://www.tcmb.gov.tr/ornek3'),
    tarih: DateTime(2026, 11, 14),
    kategori: DuyuruKategorisi.basin,
  ),
];

final _tufe = [
  GrafikNoktasi(DateTime(2026, 3), 100),
  GrafikNoktasi(DateTime(2026, 11), 118),
];

final _gecmisProvider = FutureProvider<List<GrafikNoktasi>>(
  (ref) async => _yukselen,
);

/// Bütün ekranların ortak sahte verileri.
List<Override> sahteVeriler() => [
  kullaniciProvider.overrideWith((ref) => Stream.value(null)),
  portfoyServisiProvider.overrideWithValue(null),
  portfoyOzetiProvider.overrideWith((ref) async => _ozet),
  degerGecmisiProvider.overrideWith((ref) => Stream.value(_yukselen)),
  reelGetiriProvider.overrideWith(
    (ref) async => ReelGetiriOzeti.olustur(_ozet, _tufe),
  ),
  piyasaFiyatlariProvider.overrideWith((ref) async => _fiyatlar),
  favorilerProvider.overrideWith((ref) => Stream.value(const ['BTC'])),
  gostergelerProvider.overrideWith((ref) async => _gostergeler),
  duyurularProvider.overrideWith((ref) async => _duyurular),
  profilProvider.overrideWith(
    (ref) => Stream.value(const Profil(ad: 'Sude', soyad: 'Örnek')),
  ),
  usdKurProvider.overrideWith((ref) async => 42.5),
  tekVarlikProvider.overrideWith((ref, s) async => _fiyatlar.first),
  grafikProvider.overrideWith(
    (ref, istek) async => istek.$1 == 'BTC' ? _yukselen : _dusen,
  ),
];

/// Firebase'e bağlanmayan sahte oturum servisi (e-posta doğrulama ekranı).
class _SahteAuthServisi implements AuthServisi {
  @override
  User? get kullanici => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

/// Görüntüsü alınacak bir ekran.
class GoruntuEkrani {
  const GoruntuEkrani(this.ad, this.kur, {this.hazirla});

  /// Dosya adında kullanılır.
  final String ad;

  /// Ekranı kuran widget.
  final Widget Function() kur;

  /// Ekran çizildikten sonra yapılacak dokunuşlar (sekme seçmek gibi).
  final Future<void> Function(WidgetTester tester)? hazirla;
}

Future<void> _sekme(WidgetTester tester, String ad) async {
  await tester.tap(find.text(ad).last);
  await tester.pumpAndSettle();
}

final goruntuEkranlari = <GoruntuEkrani>[
  GoruntuEkrani('giris', () => const GirisEkrani()),
  GoruntuEkrani('kayit', () => const KayitEkrani()),
  GoruntuEkrani(
    'eposta_dogrulama',
    () => ProviderScope(
      overrides: [authServisiProvider.overrideWithValue(_SahteAuthServisi())],
      child: const EpostaDogrulamaEkrani(),
    ),
  ),
  GoruntuEkrani('ana_piyasa', () => const AnaEkran()),
  GoruntuEkrani(
    'ana_portfoy',
    () => const AnaEkran(),
    hazirla: (t) => _sekme(t, 'Portföy'),
  ),
  GoruntuEkrani(
    'ana_analiz',
    () => const AnaEkran(),
    hazirla: (t) => _sekme(t, 'Analiz'),
  ),
  GoruntuEkrani(
    'ana_haberler',
    () => const AnaEkran(),
    hazirla: (t) => _sekme(t, 'Haberler'),
  ),
  GoruntuEkrani(
    'ana_profil_menusu',
    () => const AnaEkran(),
    hazirla: (t) async {
      await t.tap(find.text('K'));
      await t.pumpAndSettle();
    },
  ),
  GoruntuEkrani(
    'piyasa_bist',
    () => const Scaffold(body: PiyasaEkrani()),
    hazirla: (t) => _sekme(t, 'BIST ve kurlar'),
  ),
  GoruntuEkrani(
    'portfoy_bos',
    () => ProviderScope(
      overrides: [
        portfoyOzetiProvider.overrideWith(
          (ref) async => const PortfoyOzeti([]),
        ),
      ],
      child: const Scaffold(body: PortfolyoEkrani()),
    ),
  ),
  GoruntuEkrani(
    'piyasa_cevrimdisi',
    () => ProviderScope(
      overrides: [
        piyasaFiyatlariProvider.overrideWith(
          (ref) async => throw const PiyasaHatasi(
            'İnternet bağlantısı yok.',
            internetYok: true,
          ),
        ),
      ],
      child: const Scaffold(body: PiyasaEkrani()),
    ),
  ),
  GoruntuEkrani('analiz', () => const Scaffold(body: AnalizEkrani())),
  GoruntuEkrani(
    'analiz_tur',
    () => const Scaffold(body: AnalizEkrani()),
    hazirla: (t) => _sekme(t, 'Tür'),
  ),
  GoruntuEkrani('haberler', () => const Scaffold(body: HaberlerEkrani())),
  GoruntuEkrani('ayarlar', () => const AyarlarEkrani()),
  GoruntuEkrani('gizlilik', () => const GizlilikEkrani()),
  GoruntuEkrani('varlik_detay', () => const VarlikDetayEkrani(sembol: 'BTC')),
  GoruntuEkrani(
    'varlik_detay_dusus',
    () => const VarlikDetayEkrani(sembol: 'ETH'),
  ),
  GoruntuEkrani(
    'gecmis_detay',
    () => GecmisDetayEkrani(
      baslik: 'BIST 100',
      birim: 'puan',
      provider: _gecmisProvider,
      kaynak: 'Kaynak: TCMB EVDS. Günlük veridir.',
    ),
  ),
  GoruntuEkrani(
    'varlik_formu',
    () => const Scaffold(body: SingleChildScrollView(child: VarlikFormu())),
  ),
];

/// Bir ekranı verilen temayla çizer ve görüntüsünü karşılaştırır.
Future<void> ekraniKarsilastir(
  WidgetTester tester,
  GoruntuEkrani ekran,
  ThemeData tema,
  String dosya,
) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = ekranBoyutu * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);

  // Kayıt ekranındaki onay kutusu, temalardan bağımsız, eskiden beri
  // Flutter'ın "ListTile arka planı görünmeyebilir" uyarısını veriyor.
  // Görüntüyü etkilemediği için bu testte yok sayılıyor.
  final eskiHataYakalayici = FlutterError.onError;
  FlutterError.onError = (ayrinti) {
    if (ayrinti.exceptionAsString().contains(
      'ListTile background color or ink splashes may be invisible',
    )) {
      return;
    }
    eskiHataYakalayici?.call(ayrinti);
  };
  addTearDown(() => FlutterError.onError = eskiHataYakalayici);

  await tester.pumpWidget(
    ProviderScope(
      overrides: sahteVeriler(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: tema,
        home: ekran.kur(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  if (ekran.hazirla != null) await ekran.hazirla!(tester);
  await expectLater(find.byType(MaterialApp), matchesGoldenFile(dosya));
}
