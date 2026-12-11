// İnternetten fiyat çeken servis.
//
// Şimdilik yalnızca kripto fiyatları var (Binance'in herkese açık,
// anahtarsız API'si). BIST hisse, döviz ve altın fiyatları 5. aşamada
// TCMB EVDS ve EODHD ile eklenecek.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/varlik.dart';

/// Bir varlığın anlık fiyat bilgisi (₺).
class FiyatBilgisi {
  final double fiyat;

  /// Son 24 saatteki değişim yüzdesi.
  final double yuzde;

  const FiyatBilgisi({required this.fiyat, required this.yuzde});
}

class PiyasaServisi {
  PiyasaServisi({http.Client? istemci}) : _istemci = istemci ?? http.Client();

  final http.Client _istemci;

  static const _zamanAsimi = Duration(seconds: 10);
  static const _binance = 'https://api.binance.com/api/v3/ticker/24hr';

  /// Bir kripto paranın ₺ fiyatı.
  ///
  /// Önce doğrudan TRY çiftine bakar (ör. BTCTRY). Yoksa USDT çiftinin
  /// fiyatını USDT/TRY kuru ile ₺'ye çevirir. (Eski kod bu durumda dolar
  /// fiyatını ₺ gibi gösteriyordu, o hata burada düzeltildi.)
  Future<FiyatBilgisi?> kriptoFiyati(String sembol) async {
    final s = sembol.trim().toUpperCase();
    final tryCifti = await _binanceGetir('${s}TRY');
    if (tryCifti != null) return tryCifti;

    final usdtCifti = await _binanceGetir('${s}USDT');
    if (usdtCifti == null) return null;
    final usdtTry = await _binanceGetir('USDTTRY');
    if (usdtTry == null) return null;
    return FiyatBilgisi(
      fiyat: usdtCifti.fiyat * usdtTry.fiyat,
      yuzde: usdtCifti.yuzde,
    );
  }

  /// Portföy için birim fiyat (₺). Fiyat bulunamazsa ya da bu tür için
  /// henüz kaynak yoksa null döner; ekran bunu "fiyat yok" diye gösterir.
  Future<double?> birimFiyat(VarlikTuru tur, String sembol) async {
    switch (tur) {
      case VarlikTuru.kripto:
        return (await kriptoFiyati(sembol))?.fiyat;
      case VarlikTuru.hisse:
      case VarlikTuru.doviz:
      case VarlikTuru.altin:
        // 5. aşamada EVDS / EODHD ile gelecek.
        return null;
    }
  }

  Future<FiyatBilgisi?> _binanceGetir(String cift) async {
    try {
      final yanit = await _istemci
          .get(Uri.parse('$_binance?symbol=$cift'))
          .timeout(_zamanAsimi);
      if (yanit.statusCode != 200) return null;
      final veri = jsonDecode(yanit.body) as Map<String, dynamic>;
      final fiyat = double.tryParse('${veri['lastPrice']}');
      final yuzde = double.tryParse('${veri['priceChangePercent']}') ?? 0.0;
      if (fiyat == null || fiyat <= 0) return null;
      return FiyatBilgisi(fiyat: fiyat, yuzde: yuzde);
    } catch (e) {
      // İnternet yoksa ya da zaman aşımı olursa uygulama çökmesin.
      debugPrint('Binance $cift alınamadı: $e');
      return null;
    }
  }
}
