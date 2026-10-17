import 'dart:convert';
import 'package:http/http.dart' as http;

class HisseServisi {
  // Binance'dan kripto fiyatı çek (ücretsiz, limit yok)
  static Future<Map<String, dynamic>?> kriptofiyatiGetir(String sembol) async {
    try {
      // TRY bazlı fiyat
      final urlTRY = Uri.parse(
        'https://api.binance.com/api/v3/ticker/24hr?symbol=${sembol}TRY',
      );
      final responseTRY = await http.get(urlTRY);

      if (responseTRY.statusCode == 200) {
        final data = jsonDecode(responseTRY.body);
        return {
          'fiyat': double.parse(data['lastPrice']),
          'yuzde': double.parse(data['priceChangePercent']),
          'degisim': double.parse(data['priceChange']),
        };
      }

      // TRY yoksa USDT bazlı çek
      final urlUSDT = Uri.parse(
        'https://api.binance.com/api/v3/ticker/24hr?symbol=${sembol}USDT',
      );
      final responseUSDT = await http.get(urlUSDT);

      if (responseUSDT.statusCode == 200) {
        final data = jsonDecode(responseUSDT.body);
        return {
          'fiyat': double.parse(data['lastPrice']),
          'yuzde': double.parse(data['priceChangePercent']),
          'degisim': double.parse(data['priceChange']),
        };
      }
    } catch (e) {
      print('Kripto hata: $e');
    }
    return null;
  }

  // Döviz fiyatı çek
  static Future<Map<String, dynamic>?> dovizFiyatiGetir(String sembol) async {
    try {
      final url = Uri.parse(
        'https://api.binance.com/api/v3/ticker/24hr?symbol=${sembol}TRY',
      );
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'fiyat': double.parse(data['lastPrice']),
          'yuzde': double.parse(data['priceChangePercent']),
          'degisim': double.parse(data['priceChange']),
        };
      }
    } catch (e) {
      print('Döviz hata: $e');
    }
    return null;
  }
}
