// Sayı, para ve tarih biçimlendirme yardımcıları.
// Flutter'a bağlı değil; bu yüzden birim testlerle tek başına denenebilir.

/// Firestore'dan gelen sayıyı güvenle double'a çevirir.
///
/// Firestore bir sayıyı bazen `int` (ör. 5), bazen `double` (ör. 5.0)
/// olarak döndürür. Eski kodda `as double` kullanıldığı için int gelince
/// uygulama çöküyordu. Bu fonksiyon her iki durumu da karşılar.
double sayiyaCevir(dynamic deger) {
  if (deger is num) return deger.toDouble();
  if (deger is String) {
    return double.tryParse(deger.replaceAll(',', '.')) ?? 0.0;
  }
  return 0.0;
}

/// Kullanıcının yazdığı sayıyı okur. Türkçe klavyedeki virgülü de kabul
/// eder ("1,5" -> 1.5). Okunamazsa null döner.
double? kullaniciSayisi(String metin) {
  final temiz = metin.trim().replaceAll(' ', '').replaceAll(',', '.');
  if (temiz.isEmpty) return null;
  return double.tryParse(temiz);
}

/// Parayı Türk usulü yazar: binlik ayraç nokta, ondalık virgül.
/// Örn: 12345.6 -> "₺12.346", 12.5 -> "₺12,50". Değer yoksa "—".
String tlFormat(double? deger, {int? ondalik}) =>
    paraYazi(deger, simge: '₺', ondalik: ondalik);

/// [tlFormat] ile aynı, ama para simgesi seçilebilir (₺, \$).
String paraYazi(double? deger, {required String simge, int? ondalik}) {
  if (deger == null) return '—';
  final basamak = ondalik ?? (deger.abs() >= 1000 ? 0 : 2);
  final negatif = deger < 0;
  final parcalar = deger.abs().toStringAsFixed(basamak).split('.');
  final tam = parcalar[0];
  final buf = StringBuffer();
  for (var i = 0; i < tam.length; i++) {
    if (i > 0 && (tam.length - i) % 3 == 0) buf.write('.');
    buf.write(tam[i]);
  }
  final kusurat = parcalar.length > 1 ? ',${parcalar[1]}' : '';
  return '${negatif ? '-' : ''}$simge$buf$kusurat';
}

/// Yüzdeyi ok işaretiyle yazar: 3.254 -> "▲ %3,25", -1 -> "▼ %1,00".
String yuzdeFormat(double yuzde) {
  final ok = yuzde >= 0 ? '▲' : '▼';
  return '$ok %${yuzde.abs().toStringAsFixed(2).replaceAll('.', ',')}';
}

/// Adedi gereksiz ",0" olmadan yazar: 2 -> "2", 0.5 -> "0,5".
String adetYazi(double adet) {
  if (adet == adet.roundToDouble()) return adet.toStringAsFixed(0);
  return adet.toString().replaceAll('.', ',');
}

/// Tarihi "11.12.2026" biçiminde yazar.
String tarihYazi(DateTime t) =>
    '${t.day.toString().padLeft(2, '0')}.'
    '${t.month.toString().padLeft(2, '0')}.${t.year}';

const _ayAdlari = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', //
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
];

/// "Kasım 2026" gibi ay ve yıl.
String ayYilYazi(DateTime t) => '${_ayAdlari[t.month - 1]} ${t.year}';
