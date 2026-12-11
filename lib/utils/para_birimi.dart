// Portföy tutarlarının hangi para biriminde gösterileceği.
//
// Uygulamadaki bütün fiyatlar Türk lirasıyla hesaplanır. Kullanıcı
// "ABD doları" seçerse portföy ve analiz tutarları, TCMB'nin son
// açıkladığı dolar kuruna bölünerek gösterilir. Piyasa fiyatları ₺ kalır.
import 'bicim.dart';

enum ParaBirimi {
  tl('Türk lirası (₺)', '₺'),
  usd('ABD doları (\$)', '\$');

  const ParaBirimi(this.etiket, this.simge);

  final String etiket;
  final String simge;

  static ParaBirimi adindan(String? ad) =>
      values.firstWhere((p) => p.name == ad, orElse: () => tl);
}

/// ₺ tutarı seçilen para biriminde yazan küçük yardımcı.
class ParaBicimi {
  const ParaBicimi(this.birim, this.usdKur);

  /// Varsayılan: Türk lirası.
  static const tl = ParaBicimi(ParaBirimi.tl, null);

  final ParaBirimi birim;

  /// 1 dolar kaç ₺. Bilinmiyorsa null.
  final double? usdKur;

  /// Dolar seçili ama kur alınamadıysa tutarlar ₺ gösterilir.
  bool get kurEksik => birim == ParaBirimi.usd && (usdKur ?? 0) <= 0;

  String call(double? tl) {
    if (tl == null) return '—';
    if (birim == ParaBirimi.usd && !kurEksik) {
      return paraYazi(tl / usdKur!, simge: '\$');
    }
    return tlFormat(tl);
  }
}
