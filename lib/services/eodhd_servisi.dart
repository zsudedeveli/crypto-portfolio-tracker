// EODHD istemcisi: Borsa İstanbul hisselerinin gün sonu (EOD)
// kapanış fiyatları.
//
// Ücretsiz planda günde yalnızca 20 istek hakkı var; EODHD'nin kendi
// sayfası da bunun "denemek için yeterli, bir uygulamayı çalıştırmak
// için değil" olduğunu söylüyor. Bu yüzden her hissenin verisi telefonda
// gün boyu saklanır ve aynı gün ikinci kez istenmez.
//
// Sembol biçimi: "THYAO.IS" (IS = Borsa İstanbul).
// Veriler gün sonudur; gün içi anlık fiyat değildir.
import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException;

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/anahtarlar.dart';
import '../models/piyasa.dart';
import 'piyasa_servisi.dart' show PiyasaHatasi;

class EodhdServisi {
  EodhdServisi({
    http.Client? istemci,
    this.anahtar = eodhdAnahtari,
    Future<SharedPreferences> Function()? depo,
  }) : _istemci = istemci ?? http.Client(),
       _depo = depo ?? SharedPreferences.getInstance;

  final http.Client _istemci;

  /// API anahtarı (varsayılan: .env'den gelen).
  final String anahtar;
  final Future<SharedPreferences> Function() _depo;

  static const _zamanAsimi = Duration(seconds: 15);

  bool get anahtarVar => anahtar.isNotEmpty;

  /// Bir hissenin son bir yıllık günlük kapanışları (eskiden yeniye).
  /// Aynı gün içinde ikinci çağrı telefondaki kopyayı kullanır.
  Future<List<GrafikNoktasi>> birYillikKapanislar(String hisse) async {
    final kod = hisse.trim().toUpperCase();
    final bugun = DateTime.now();
    final gun = '${bugun.year}-${bugun.month}-${bugun.day}';
    final depoAnahtari = 'eodhd|$kod|$gun';

    final depo = await _depo();
    final saklanan = depo.getString(depoAnahtari);
    if (saklanan != null) {
      return eodhdYanitiniCoz(jsonDecode(saklanan));
    }

    if (!anahtarVar) {
      throw const PiyasaHatasi(
        'EODHD anahtarı eklenmemiş. .env dosyasına EODHD_API_KEY yaz ve '
        'uygulamayı --dart-define-from-file=.env ile çalıştır.',
      );
    }
    final baslangic = bugun.subtract(const Duration(days: 366));
    final from =
        '${baslangic.year}-${baslangic.month.toString().padLeft(2, '0')}-'
        '${baslangic.day.toString().padLeft(2, '0')}';
    final adres = Uri.https('eodhd.com', '/api/eod/$kod.IS', {
      'api_token': anahtar,
      'fmt': 'json',
      'from': from,
    });

    final http.Response yanit;
    try {
      yanit = await _istemci.get(adres).timeout(_zamanAsimi);
    } on SocketException {
      throw const PiyasaHatasi(
        'İnternet bağlantısı yok. Hisse verisi alınamadı.',
        internetYok: true,
      );
    } on TimeoutException {
      throw const PiyasaHatasi(
        'EODHD sunucusu geç yanıt verdi.',
        internetYok: true,
      );
    } on http.ClientException {
      throw const PiyasaHatasi(
        'EODHD sunucusuna bağlanılamadı.',
        internetYok: true,
      );
    }
    switch (yanit.statusCode) {
      case 200:
        break;
      case 401:
      case 403:
        throw const PiyasaHatasi(
          'EODHD anahtarı reddedildi ya da bu veri ücretsiz planda yok.',
        );
      case 402:
      case 429:
        throw const PiyasaHatasi(
          'EODHD günlük ücretsiz istek hakkı (20) doldu. Yarın tekrar dene.',
        );
      case 404:
        throw PiyasaHatasi('$kod Borsa İstanbul\'da bulunamadı.');
      default:
        throw PiyasaHatasi('EODHD yanıt vermedi (${yanit.statusCode}).');
    }

    final List<GrafikNoktasi> noktalar;
    try {
      noktalar = eodhdYanitiniCoz(jsonDecode(yanit.body));
    } on FormatException {
      throw const PiyasaHatasi('EODHD beklenmedik bir yanıt döndürdü.');
    }
    // Eski günlerin kopyalarını sil, bugününkünü sakla.
    for (final k in depo.getKeys().where((k) => k.startsWith('eodhd|$kod|'))) {
      await depo.remove(k);
    }
    await depo.setString(depoAnahtari, yanit.body);
    return noktalar;
  }

  /// Son gün sonu kapanışı (₺). Veri yoksa null.
  Future<double?> sonKapanis(String hisse) async {
    final liste = await birYillikKapanislar(hisse);
    return liste.isEmpty ? null : liste.last.fiyat;
  }
}

/// EODHD /api/eod yanıtını okur:
///   [{"date": "2026-12-10", "close": 312.5, "adjusted_close": ...}, ...]
List<GrafikNoktasi> eodhdYanitiniCoz(dynamic veri) {
  if (veri is! List) throw const FormatException('liste değil');
  final noktalar = <GrafikNoktasi>[];
  for (final satir in veri.whereType<Map>()) {
    final tarih = DateTime.tryParse('${satir['date']}');
    final kapanis = satir['close'];
    if (tarih == null || kapanis is! num || kapanis <= 0) continue;
    noktalar.add(GrafikNoktasi(tarih, kapanis.toDouble()));
  }
  noktalar.sort((a, b) => a.zaman.compareTo(b.zaman));
  return noktalar;
}
