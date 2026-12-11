// TCMB duyuruları (RSS).
//
// Kaynak: tcmb.gov.tr > RSS sayfasındaki "Basın Duyuruları" ve
// "PPK Kararları" akışları. TCMB'nin kullanım şartları, bilgilerin
// kaynak gösterilerek yayımlanmasına izin veriyor; ticari kullanım
// TCMB'nin yazılı iznine tabi. Bu yüzden ekranda kaynak her zaman
// yazılır ve duyurunun kendisi TCMB sitesinde açılır; uygulama metni
// kopyalamaz, değiştirmez, yorum eklemez.
//
// DİKKAT: Akışın tam XML biçimini bu ortamdan indiremedim (erişim
// kapalıydı). Çözümleyici bu yüzden esnek yazıldı: tarih, standart
// pubDate alanında olmasa da Türkçe biçimde ("10 Ara 2026 14:00:00")
// bulunur; göreli bağlantılar tcmb.gov.tr adresine tamamlanır.
import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

import '../models/duyuru.dart';
import 'piyasa_servisi.dart';

const tcmbAdresi = 'https://www.tcmb.gov.tr';

class HaberServisi {
  HaberServisi({http.Client? istemci}) : _istemci = istemci ?? http.Client();

  final http.Client _istemci;

  static Uri akisAdresi(DuyuruKategorisi k) => Uri.parse(
    '$tcmbAdresi/wps/wcm/connect/TR/TCMB+TR/Bottom+Menu/Diger/RSS/${k.rssAdi}',
  );

  /// Bütün kategorilerdeki duyurular, yeniden eskiye. Aynı duyuru iki
  /// akışta da varsa bir kez gösterilir. Akışlardan biri açılamazsa
  /// diğeriyle devam edilir; ikisi de açılamazsa hata verilir.
  Future<List<Duyuru>> duyurular() async {
    final sonuclar = <Duyuru>[];
    Object? sonHata;
    for (final k in DuyuruKategorisi.values) {
      try {
        sonuclar.addAll(await _akis(k));
      } catch (h) {
        sonHata = h;
      }
    }
    if (sonuclar.isEmpty && sonHata != null) throw sonHata;

    // PPK kararı ikisinde de olabilir; PPK etiketi kalsın.
    final tekil = <String, Duyuru>{};
    for (final d in sonuclar) {
      final anahtar = d.baglanti.toString();
      if (!tekil.containsKey(anahtar) || d.kategori == DuyuruKategorisi.ppk) {
        tekil[anahtar] = d;
      }
    }
    return tekil.values.toList()..sort(
      (a, b) =>
          (b.tarih ?? DateTime(1900)).compareTo(a.tarih ?? DateTime(1900)),
    );
  }

  Future<List<Duyuru>> _akis(DuyuruKategorisi k) async {
    final http.Response yanit;
    try {
      yanit = await _istemci
          .get(akisAdresi(k))
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const PiyasaHatasi('TCMB sitesi yanıt vermedi.');
    } on SocketException {
      throw const PiyasaHatasi('İnternet bağlantısı yok.', internetYok: true);
    } on http.ClientException {
      throw const PiyasaHatasi('İnternet bağlantısı yok.', internetYok: true);
    }
    if (yanit.statusCode != 200) {
      throw PiyasaHatasi('TCMB duyuruları alınamadı (${yanit.statusCode}).');
    }
    return rssCoz(yanit.body, k);
  }
}

/// Yalnızca TCMB'nin kendi sitesine giden bağlantılar açılır. Akışa
/// başka bir adres karışırsa (ör. bozuk ya da değiştirilmiş veri)
/// kullanıcı oraya yönlendirilmez.
bool guvenliTcmbBaglantisi(Uri u) =>
    u.scheme == 'https' &&
    (u.host == 'www.tcmb.gov.tr' || u.host == 'tcmb.gov.tr');

/// RSS (ya da Atom) metnini duyurulara çevirir. Bozuk ya da güvensiz
/// bağlantılı kayıtlar atlanır.
List<Duyuru> rssCoz(String metin, DuyuruKategorisi kategori) {
  final XmlDocument belge;
  try {
    belge = XmlDocument.parse(metin);
  } on XmlException {
    throw const PiyasaHatasi('TCMB duyuru akışı beklenmeyen biçimde geldi.');
  }

  final kayitlar = [
    ...belge.findAllElements('item'),
    ...belge.findAllElements('entry'),
  ];
  final liste = <Duyuru>[];
  for (final k in kayitlar) {
    final baslik = _cocukMetni(k, 'title')?.trim() ?? '';
    final baglanti = _baglanti(k);
    if (baslik.isEmpty || baglanti == null) continue;
    liste.add(
      Duyuru(
        baslik: baslik.replaceAll(RegExp(r'\s+'), ' '),
        baglanti: baglanti,
        tarih: _tarih(k),
        kategori: kategori,
      ),
    );
  }
  return liste;
}

String? _cocukMetni(XmlElement e, String ad) {
  for (final c in e.childElements) {
    if (c.name.local == ad) return c.innerText;
  }
  return null;
}

Uri? _baglanti(XmlElement e) {
  String? ham;
  for (final c in e.childElements) {
    if (c.name.local != 'link') continue;
    ham = c.getAttribute('href') ?? c.innerText; // Atom: href, RSS: metin
    break;
  }
  ham ??= _cocukMetni(e, 'guid');
  if (ham == null || ham.trim().isEmpty) return null;
  final u = Uri.tryParse(Uri.encodeFull(Uri.decodeFull(ham.trim())));
  if (u == null) return null;
  final tam = u.hasScheme ? u : Uri.parse(tcmbAdresi).resolveUri(u);
  return guvenliTcmbBaglantisi(tam) ? tam : null;
}

/// Önce bilinen tarih alanlarına, bulamazsa bütün alt alanlara bakar.
DateTime? _tarih(XmlElement e) {
  for (final ad in ['pubDate', 'published', 'updated', 'date']) {
    final t = _cocukMetni(e, ad);
    final cozulmus = t == null ? null : tarihCoz(t);
    if (cozulmus != null) return cozulmus;
  }
  for (final c in e.childElements) {
    final cozulmus = tarihCoz(c.innerText);
    if (cozulmus != null) return cozulmus;
  }
  return null;
}

const _aylar = {
  'oca': 1,
  'şub': 2,
  'sub': 2,
  'mar': 3,
  'nis': 4,
  'may': 5,
  'haz': 6,
  'tem': 7,
  'ağu': 8,
  'agu': 8,
  'eyl': 9,
  'eki': 10,
  'kas': 11,
  'ara': 12,
  'jan': 1,
  'feb': 2,
  'apr': 4,
  'jun': 6,
  'jul': 7,
  'aug': 8,
  'sep': 9,
  'oct': 10,
  'nov': 11,
  'dec': 12,
};

/// "10 Ara 2026 14:00:00", "Thu, 10 Dec 2026 14:00:00 +0300" ya da
/// ISO biçimindeki tarihi okur. Saat dilimi verilmemişse Türkiye saati
/// kabul edilir (cihazın saatine göre gösterilir).
DateTime? tarihCoz(String metin) {
  final m = metin.trim();
  final iso = RegExp(r'^\d{4}-\d{2}-\d{2}').hasMatch(m)
      ? DateTime.tryParse(m)
      : null;
  if (iso != null) return iso.toLocal();

  final r = RegExp(
    r'(\d{1,2})\s+([A-Za-zÇĞİÖŞÜçğıöşü]{3})[A-Za-zÇĞİÖŞÜçğıöşü]*\s+(\d{4})(?:\s+(\d{1,2}):(\d{2})(?::(\d{2}))?)?(?:\s+([+-]\d{4}|GMT|UTC))?',
  ).firstMatch(m);
  if (r == null) return null;
  final ay = _aylar[r.group(2)!.toLowerCase()];
  if (ay == null) return null;
  final gun = int.parse(r.group(1)!);
  final yil = int.parse(r.group(3)!);
  final saat = int.tryParse(r.group(4) ?? '') ?? 0;
  final dakika = int.tryParse(r.group(5) ?? '') ?? 0;
  final saniye = int.tryParse(r.group(6) ?? '') ?? 0;

  // Önce UTC olarak kur, sonra saat farkını düş.
  var fark = const Duration(hours: 3); // Türkiye (UTC+3)
  final dilim = r.group(7);
  if (dilim == 'GMT' || dilim == 'UTC') {
    fark = Duration.zero;
  } else if (dilim != null) {
    final isaret = dilim.startsWith('-') ? -1 : 1;
    fark = Duration(
      hours: isaret * int.parse(dilim.substring(1, 3)),
      minutes: isaret * int.parse(dilim.substring(3, 5)),
    );
  }
  return DateTime.utc(
    yil,
    ay,
    gun,
    saat,
    dakika,
    saniye,
  ).subtract(fark).toLocal();
}
