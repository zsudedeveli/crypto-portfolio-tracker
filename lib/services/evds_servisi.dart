// TCMB EVDS (Elektronik Veri Dağıtım Sistemi) istemcisi.
//
// Ücretsiz ve resmi kaynak; kayıt olup profil sayfasından API anahtarı
// alınır. Anahtar "key" adlı HTTP başlığıyla gönderilir.
// Belge: https://evds3.tcmb.gov.tr (EVDS Web Servis ve API Kullanımı)
//
// Veriler günlüktür (anlık değil). Bir istekte en fazla 1000 gözlem gelir.
import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException;

import 'package:http/http.dart' as http;

import '../config/anahtarlar.dart';
import '../models/piyasa.dart';
import 'piyasa_servisi.dart' show PiyasaHatasi;

class EvdsServisi {
  EvdsServisi({http.Client? istemci, this.anahtar = evdsAnahtari})
    : _istemci = istemci ?? http.Client();

  final http.Client _istemci;

  /// API anahtarı (varsayılan: .env'den gelen).
  final String anahtar;

  static const _taban = 'https://evds3.tcmb.gov.tr/igmevdsms-dis/';
  static const _zamanAsimi = Duration(seconds: 15);
  static const _onbellekSuresi = Duration(hours: 1);

  // Aynı seri bir saat içinde tekrar istenmesin (veri zaten günlük).
  final _onbellek = <String, (DateTime, List<GrafikNoktasi>)>{};

  bool get anahtarVar => anahtar.isNotEmpty;

  /// Bir serinin [baslangic]–[bitis] arası değerleri (boş günler atlanır).
  Future<List<GrafikNoktasi>> seri(
    String kod, {
    required DateTime baslangic,
    DateTime? bitis,
  }) async {
    final son = bitis ?? DateTime.now();
    final onbellekAnahtari = '$kod|${_tarih(baslangic)}|${_tarih(son)}';
    final kayit = _onbellek[onbellekAnahtari];
    if (kayit != null &&
        DateTime.now().difference(kayit.$1) < _onbellekSuresi) {
      return kayit.$2;
    }

    final noktalar = evdsYanitiniCoz(await _hamGetir(kod, baslangic, son), kod);
    _onbellek[onbellekAnahtari] = (DateTime.now(), noktalar);
    return noktalar;
  }

  /// Birden çok seriyi tek istekte alır (EVDS kodları "-" ile birleştirir).
  /// Dönen harita: seri kodu -> noktalar.
  Future<Map<String, List<GrafikNoktasi>>> cokluSeri(
    List<String> kodlar, {
    required DateTime baslangic,
  }) async {
    final birlesik = kodlar.join('-');
    final ham = await _hamGetir(birlesik, baslangic, DateTime.now());
    return {for (final k in kodlar) k: evdsYanitiniCoz(ham, k)};
  }

  /// Serinin en son açıklanan değeri. Hafta sonu ve tatillerde veri
  /// olmadığı için son 15 güne bakılır.
  Future<GrafikNoktasi?> sonDeger(String kod) async {
    final bugun = DateTime.now();
    final liste = await seri(
      kod,
      baslangic: bugun.subtract(const Duration(days: 15)),
    );
    return liste.isEmpty ? null : liste.last;
  }

  /// EVDS'ye istek atar, çözülmüş JSON'u döndürür.
  Future<dynamic> _hamGetir(
    String kod,
    DateTime baslangic,
    DateTime son,
  ) async {
    if (!anahtarVar) {
      throw const PiyasaHatasi(
        'TCMB EVDS anahtarı eklenmemiş. .env dosyasına EVDS_API_KEY yaz '
        've uygulamayı --dart-define-from-file=.env ile çalıştır.',
      );
    }
    final adres =
        '${_taban}series=$kod&startDate=${_tarih(baslangic)}'
        '&endDate=${_tarih(son)}&type=json';
    final http.Response yanit;
    try {
      yanit = await _istemci
          .get(Uri.parse(adres), headers: {'key': anahtar})
          .timeout(_zamanAsimi);
    } on SocketException {
      throw const PiyasaHatasi(
        'İnternet bağlantısı yok. TCMB verileri alınamadı.',
        internetYok: true,
      );
    } on TimeoutException {
      throw const PiyasaHatasi(
        'TCMB sunucusu geç yanıt verdi. Tekrar dene.',
        internetYok: true,
      );
    } on http.ClientException {
      throw const PiyasaHatasi(
        'TCMB sunucusuna bağlanılamadı.',
        internetYok: true,
      );
    }
    if (yanit.statusCode == 403) {
      throw const PiyasaHatasi(
        'TCMB EVDS anahtarı reddedildi. Anahtarı EVDS profil sayfasından '
        'yeniden kopyala.',
      );
    }
    if (yanit.statusCode != 200) {
      throw PiyasaHatasi('TCMB EVDS yanıt vermedi (${yanit.statusCode}).');
    }
    try {
      final veri = jsonDecode(yanit.body);
      if (veri is Map && veri['items'] is List) return veri;
    } on FormatException {
      // aşağıdaki hata fırlatılır
    }
    throw const PiyasaHatasi('TCMB EVDS beklenmedik bir yanıt döndürdü.');
  }

  static String _tarih(DateTime t) =>
      '${t.day.toString().padLeft(2, '0')}-'
      '${t.month.toString().padLeft(2, '0')}-${t.year}';
}

/// EVDS JSON yanıtını grafik noktalarına çevirir.
///
/// Beklenen biçim (EVDS2'den bilinen; EVDS3'te aynı olduğunu
/// varsayıyoruz):
///   {"items": [{"Tarih": "02-12-2026", "TP_DK_USD_A": "34.51"}, ...]}
/// Seri kodundaki noktalar alan adında alt çizgiye dönüşür.
/// Aylık serilerde tarih "2026-11" biçiminde gelebilir.
List<GrafikNoktasi> evdsYanitiniCoz(dynamic veri, String kod) {
  if (veri is! Map || veri['items'] is! List) {
    throw const FormatException('items yok');
  }
  final alan = kod.replaceAll('.', '_');
  final noktalar = <GrafikNoktasi>[];
  for (final satir in (veri['items'] as List).whereType<Map>()) {
    final deger = double.tryParse('${satir[alan]}'.replaceAll(',', '.'));
    final tarih = evdsTarihiCoz('${satir['Tarih']}');
    if (deger == null || tarih == null) continue; // tatil günleri boş gelir
    noktalar.add(GrafikNoktasi(tarih, deger));
  }
  noktalar.sort((a, b) => a.zaman.compareTo(b.zaman));
  return noktalar;
}

/// "02-12-2026" ya da "2026-11" / "2026-1" biçimindeki tarihi okur.
DateTime? evdsTarihiCoz(String metin) {
  final gunluk = RegExp(r'^(\d{2})-(\d{2})-(\d{4})$').firstMatch(metin);
  if (gunluk != null) {
    return DateTime(
      int.parse(gunluk[3]!),
      int.parse(gunluk[2]!),
      int.parse(gunluk[1]!),
    );
  }
  final aylik = RegExp(r'^(\d{4})-(\d{1,2})$').firstMatch(metin);
  if (aylik != null) {
    return DateTime(int.parse(aylik[1]!), int.parse(aylik[2]!));
  }
  return null;
}
