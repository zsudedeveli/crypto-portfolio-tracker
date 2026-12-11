// İnternetten fiyat çeken servis.
//
// Kripto: Binance'in herkese açık, anahtarsız piyasa verisi API'si
// (https://developers.binance.com/docs/binance-spot-api-docs).
// Döviz, gram altın ve BIST 100: TCMB EVDS (evds_servisi.dart).
// BIST hisseleri: EODHD gün sonu verisi (eodhd_servisi.dart).
import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException;

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:http/http.dart' as http;

import '../models/piyasa.dart';
import '../models/varlik.dart';
import 'eodhd_servisi.dart';
import 'evds_seriler.dart';
import 'evds_servisi.dart';

/// Fiyat alınamadığında ekranda gösterilecek Türkçe mesajı taşır.
class PiyasaHatasi implements Exception {
  const PiyasaHatasi(this.mesaj, {this.internetYok = false});
  final String mesaj;

  /// true ise "çevrimdışı" ekranı gösterilir.
  final bool internetYok;

  @override
  String toString() => mesaj;
}

class PiyasaServisi {
  PiyasaServisi({http.Client? istemci, EvdsServisi? evds, EodhdServisi? eodhd})
    : _istemci = istemci ?? http.Client(),
      evds = evds ?? EvdsServisi(),
      eodhd = eodhd ?? EodhdServisi();

  final http.Client _istemci;
  final EvdsServisi evds;
  final EodhdServisi eodhd;

  static const _zamanAsimi = Duration(seconds: 10);
  static const _taban = 'https://api.binance.com/api/v3';

  // ---------------------------------------------------------------
  // Kripto
  // ---------------------------------------------------------------

  /// Binance'te ₺ ile işlem gören tüm kripto sembolleri (arama için).
  Future<List<String>> trySemboller() async {
    final veri = await _getir('$_taban/ticker/price') as List<dynamic>;
    return trySembolleriniAyikla(veri);
  }

  /// Verilen sembollerin (ör. ["BTC","ETH"]) 24 saatlik özetleri.
  /// Binance'te ₺ çifti olmayan semboller listede yer almaz.
  Future<List<PiyasaVarligi>> topluFiyat(List<String> semboller) async {
    if (semboller.isEmpty) return const [];
    final ciftler = jsonEncode([for (final s in semboller) '${s}TRY']);
    final adres = '$_taban/ticker/24hr?symbols=${Uri.encodeComponent(ciftler)}';
    final veri = await _getir(adres) as List<dynamic>;
    final sonuc = {
      for (final e in veri.cast<Map<String, dynamic>>())
        if (piyasaVarligiCoz(e) case final v?) v.sembol: v,
    };
    // Kullanıcının sırası korunsun.
    return [for (final s in semboller) ?sonuc[s]];
  }

  /// Bir sembolün grafik noktaları (kapanış fiyatları).
  Future<List<GrafikNoktasi>> grafik(
    String sembol,
    GrafikAraligi aralik,
  ) async {
    final adres =
        '$_taban/klines?symbol=${sembol}TRY'
        '&interval=${aralik.mumAraligi}&limit=${aralik.mumSayisi}';
    final veri = await _getir(adres) as List<dynamic>;
    return mumlariCoz(veri);
  }

  /// Tek bir kriptonun ₺ fiyatı. ₺ çifti yoksa USDT fiyatını USDT/TRY
  /// kuruyla çevirir. (Eski kod bu durumda dolar fiyatını ₺ gibi
  /// gösteriyordu, o hata düzeltildi.)
  Future<double?> kriptoFiyati(String sembol) async {
    final s = sembol.trim().toUpperCase();
    final dogrudan = await _tekFiyat('${s}TRY');
    if (dogrudan != null) return dogrudan;
    final usdt = await _tekFiyat('${s}USDT');
    if (usdt == null) return null;
    final kur = await _tekFiyat('USDTTRY');
    return kur == null ? null : usdt * kur;
  }

  /// Portföy için birim fiyat (₺). Fiyat alınamazsa null döner; ekran
  /// bunu "fiyat yok" diye gösterir ve hesapta alış fiyatını kullanır.
  Future<double?> birimFiyat(VarlikTuru tur, String sembol) async {
    final s = sembol.trim().toUpperCase();
    try {
      switch (tur) {
        case VarlikTuru.kripto:
          return await kriptoFiyati(s);
        case VarlikTuru.hisse:
          return await eodhd.sonKapanis(s);
        case VarlikTuru.doviz:
          final seri = EvdsSerileri.dovizler[s];
          if (seri == null) return null;
          return (await evds.sonDeger(seri.kod))?.fiyat;
        case VarlikTuru.altin:
          return (await evds.sonDeger(EvdsSerileri.gramAltin.kod))?.fiyat;
      }
    } on PiyasaHatasi catch (e) {
      debugPrint('$s fiyatı alınamadı: ${e.mesaj}');
      return null;
    }
  }

  Future<double?> _tekFiyat(String cift) async {
    try {
      final veri = await _getir(
        '$_taban/ticker/price?symbol=$cift',
      ) as Map<String, dynamic>;
      final f = double.tryParse('${veri['price']}');
      return (f != null && f > 0) ? f : null;
    } on PiyasaHatasi {
      return null;
    }
  }

  /// GET isteği atar, JSON döndürür; hataları [PiyasaHatasi]'na çevirir.
  Future<dynamic> _getir(String adres) async {
    try {
      final yanit = await _istemci.get(Uri.parse(adres)).timeout(_zamanAsimi);
      if (yanit.statusCode == 429 || yanit.statusCode == 418) {
        throw const PiyasaHatasi(
          'Çok sık istek gönderildi. Biraz bekleyip tekrar dene.',
        );
      }
      if (yanit.statusCode != 200) {
        throw PiyasaHatasi(
          'Fiyat sunucusu yanıt vermedi (${yanit.statusCode}).',
        );
      }
      return jsonDecode(yanit.body);
    } on SocketException {
      throw const PiyasaHatasi(
        'İnternet bağlantısı yok. Bağlantını kontrol edip tekrar dene.',
        internetYok: true,
      );
    } on TimeoutException {
      throw const PiyasaHatasi(
        'Fiyat sunucusu çok geç yanıt verdi. Tekrar dene.',
        internetYok: true,
      );
    } on http.ClientException {
      throw const PiyasaHatasi(
        'Bağlantı kurulamadı. İnternetini kontrol et.',
        internetYok: true,
      );
    } on FormatException {
      throw const PiyasaHatasi('Sunucudan beklenmedik bir yanıt geldi.');
    }
  }
}

// -----------------------------------------------------------------
// Ayrıştırıcılar: Binance yanıtını modele çeviren saf fonksiyonlar.
// İnternete çıkmadan test edilebilsinler diye sınıfın dışında.
// -----------------------------------------------------------------

/// ticker/price listesinden "...TRY" ile biten sembolleri alır
/// ("BTCTRY" -> "BTC"), alfabetik sıralar.
List<String> trySembolleriniAyikla(List<dynamic> veri) {
  final liste = <String>{};
  for (final e in veri) {
    final cift = (e as Map<String, dynamic>)['symbol']?.toString() ?? '';
    if (cift.endsWith('TRY') && cift.length > 3) {
      liste.add(cift.substring(0, cift.length - 3));
    }
  }
  return liste.toList()..sort();
}

/// ticker/24hr kaydını [PiyasaVarligi]'na çevirir. ₺ çifti değilse ya da
/// fiyat okunamazsa null.
PiyasaVarligi? piyasaVarligiCoz(Map<String, dynamic> e) {
  final cift = e['symbol']?.toString() ?? '';
  if (!cift.endsWith('TRY')) return null;
  final fiyat = double.tryParse('${e['lastPrice']}');
  if (fiyat == null || fiyat <= 0) return null;
  return PiyasaVarligi(
    sembol: cift.substring(0, cift.length - 3),
    fiyat: fiyat,
    yuzde24s: double.tryParse('${e['priceChangePercent']}') ?? 0,
    yuksek24s: double.tryParse('${e['highPrice']}') ?? fiyat,
    dusuk24s: double.tryParse('${e['lowPrice']}') ?? fiyat,
  );
}

/// klines yanıtını grafik noktalarına çevirir.
/// Her mum: [açılış zamanı(ms), açılış, en yüksek, en düşük, kapanış, ...]
List<GrafikNoktasi> mumlariCoz(List<dynamic> veri) {
  final noktalar = <GrafikNoktasi>[];
  for (final m in veri) {
    if (m is! List || m.length < 5) continue;
    final zaman = m[0];
    final kapanis = double.tryParse('${m[4]}');
    if (zaman is! int || kapanis == null) continue;
    noktalar.add(
      GrafikNoktasi(DateTime.fromMillisecondsSinceEpoch(zaman), kapanis),
    );
  }
  return noktalar;
}
