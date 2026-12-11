// TCMB duyuru akışı çözümleyicisi ve Haberler ekranının testleri.
// İnternete çıkmaz; sahte akış metinleri kullanır.
import 'package:asap/models/duyuru.dart';
import 'package:asap/providers/haber_providerlari.dart';
import 'package:asap/screens/haberler_ekrani.dart';
import 'package:asap/services/haber_servisi.dart';
import 'package:asap/services/piyasa_servisi.dart';
import 'package:asap/widgets/ortak.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// TCMB akışına benzer örnek: CDATA başlık, göreli bağlantı, Türkçe tarih.
const _rss = '''<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0"><channel>
  <title>Basın Duyuruları</title>
  <item>
    <title><![CDATA[Faiz Oranlarına İlişkin Basın Duyurusu (2026-53)]]></title>
    <link>/wps/wcm/connect/TR/TCMB+TR/Main+Menu/Duyurular/Basin/2026/DUY2026-53</link>
    <yayinTarihi>10 Ara 2026 14:00:00</yayinTarihi>
  </item>
  <item>
    <title><![CDATA[Türk Lirası Likidite Yönetimine İlişkin Basın Duyurusu (2026-51)]]></title>
    <link>/wps/wcm/connect/TR/TCMB+TR/Main+Menu/Duyurular/Basin/2026/DUY2026-51</link>
    <pubDate>Thu, 26 Nov 2026 18:27:14 +0300</pubDate>
  </item>
  <item>
    <title>Başka siteye giden kayıt</title>
    <link>https://kotu-site.example/tuzak</link>
  </item>
  <item><title></title><link>/bos-baslik</link></item>
</channel></rss>''';

void main() {
  group('rssCoz', () {
    test('başlık, tam adres ve tarih okunur; güvensiz kayıt atlanır', () {
      final d = rssCoz(_rss, DuyuruKategorisi.basin);
      expect(d.length, 2);
      expect(
        d.first.baslik,
        'Faiz Oranlarına İlişkin Basın Duyurusu (2026-53)',
      );
      expect(d.first.baglanti.host, 'www.tcmb.gov.tr');
      expect(d.first.baglanti.path, contains('DUY2026-53'));
      expect(d.first.tarih, DateTime.utc(2026, 12, 10, 11).toLocal());
      expect(d.last.tarih, DateTime.utc(2026, 11, 26, 15, 27, 14).toLocal());
    });

    test('Atom biçimi de okunur', () {
      const atom = '''<feed xmlns="http://www.w3.org/2005/Atom">
        <entry><title>PPK Kararı</title>
          <link href="https://www.tcmb.gov.tr/x/ppk-1"/>
          <updated>2026-12-10T14:00:00+03:00</updated></entry></feed>''';
      final d = rssCoz(atom, DuyuruKategorisi.ppk);
      expect(d.single.baslik, 'PPK Kararı');
      expect(d.single.tarih, DateTime.utc(2026, 12, 10, 11).toLocal());
    });

    test('XML değilse anlaşılır hata', () {
      expect(
        () => rssCoz('<html><body>Bakım', DuyuruKategorisi.basin),
        throwsA(isA<PiyasaHatasi>()),
      );
    });
  });

  test('yalnızca https TCMB adresleri güvenli sayılır', () {
    expect(
      guvenliTcmbBaglantisi(Uri.parse('https://www.tcmb.gov.tr/a')),
      isTrue,
    );
    expect(
      guvenliTcmbBaglantisi(Uri.parse('http://www.tcmb.gov.tr/a')),
      isFalse,
    );
    expect(
      guvenliTcmbBaglantisi(Uri.parse('https://tcmb.gov.tr.kotu.com/a')),
      isFalse,
    );
  });

  test('tarihCoz biçimleri', () {
    expect(tarihCoz('5 Şub 2026'), DateTime.utc(2026, 2, 4, 21).toLocal());
    expect(
      tarihCoz('Wed, 10 Dec 2026 11:00:00 GMT'),
      DateTime.utc(2026, 12, 10, 11).toLocal(),
    );
    expect(tarihCoz('tarih yok'), isNull);
  });

  test(
    'iki akış birleşir, aynı duyuru bir kez ve PPK etiketiyle görünür',
    () async {
      const ppk = '''<rss><channel><item>
      <title>Faiz Oranlarına İlişkin Basın Duyurusu (2026-53)</title>
      <link>/wps/wcm/connect/TR/TCMB+TR/Main+Menu/Duyurular/Basin/2026/DUY2026-53</link>
      <pubDate>10 Ara 2026 14:00:00</pubDate></item></channel></rss>''';
      final dogru = HaberServisi(
        istemci: MockClient(
          (istek) async => http.Response(
            istek.url.path.contains('PPK') ? ppk : _rss,
            200,
            headers: {'content-type': 'application/xml; charset=utf-8'},
          ),
        ),
      );
      final d = await dogru.duyurular();
      expect(d.length, 2);
      expect(d.first.kategori, DuyuruKategorisi.ppk);
      expect(d.first.tarih!.isAfter(d.last.tarih!), isTrue);
    },
  );

  test('bir akış açılmazsa diğeriyle devam edilir', () async {
    final servis = HaberServisi(
      istemci: MockClient(
        (istek) async => istek.url.path.contains('PPK')
            ? http.Response('', 500)
            : http.Response(
                _rss,
                200,
                headers: {'content-type': 'application/xml; charset=utf-8'},
              ),
      ),
    );
    expect((await servis.duyurular()).length, 2);
  });

  testWidgets('Haberler ekranı duyuruları, kaynağı ve uyarıyı gösterir', (
    tester,
  ) async {
    final liste = rssCoz(_rss, DuyuruKategorisi.basin);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [duyurularProvider.overrideWith((ref) async => liste)],
        child: const MaterialApp(home: Scaffold(body: HaberlerEkrani())),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Faiz Oranlarına İlişkin Basın Duyurusu (2026-53)'),
      findsOneWidget,
    );
    expect(find.textContaining('Kaynak: Türkiye Cumhuriyet'), findsOneWidget);
    expect(find.text(TavsiyeNotu.metin), findsOneWidget);

    await tester.tap(find.text('PPK kararı'));
    await tester.pumpAndSettle();
    expect(find.text('Şu an gösterilecek duyuru yok.'), findsOneWidget);
  });
}
