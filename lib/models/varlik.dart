// Portföydeki tek bir varlığın (ör. 0,5 BTC) veri modeli.
//
// Firestore'daki yeri: portfoyler/{uid}/varliklar/{id}
// Alanlar: sembol, tur, adet, alisFiyati, islemTarihi, eklemeTarihi
import '../utils/bicim.dart';

/// Desteklenen varlık türleri.
enum VarlikTuru {
  kripto('Kripto', 'örn: BTC, ETH, SOL'),
  hisse('Hisse (BIST)', 'örn: THYAO, ASELS'),
  doviz('Döviz', 'USD, EUR ya da GBP'),
  altin('Altın', 'GRAM (gram altın)');

  const VarlikTuru(this.etiket, this.ornek);

  /// Ekranda görünen ad.
  final String etiket;

  /// Sembol kutusunda gösterilen örnek.
  final String ornek;

  /// Firestore'daki yazıdan türü bulur. Eski kayıtlarda "tur" alanı
  /// yoktu; onlar kripto olarak eklenmişti.
  static VarlikTuru metindenBul(dynamic metin) {
    for (final t in VarlikTuru.values) {
      if (t.name == metin) return t;
    }
    return VarlikTuru.kripto;
  }
}

class Varlik {
  final String id;
  final String sembol;
  final VarlikTuru tur;
  final double adet;

  /// Birim alış fiyatı (₺).
  final double alisFiyati;

  /// Kullanıcının seçtiği alış (işlem) tarihi.
  final DateTime? islemTarihi;

  const Varlik({
    required this.id,
    required this.sembol,
    required this.tur,
    required this.adet,
    required this.alisFiyati,
    this.islemTarihi,
  });

  /// Firestore belgesinden model oluşturur. Eksik ya da yanlış tipteki
  /// alanlarda çökmez, makul bir varsayılan kullanır.
  factory Varlik.haritadan(String id, Map<String, dynamic> veri) {
    // Eski kayıtlarda yalnızca "eklemeTarihi" vardı.
    final tarih =
        _tarihOku(veri['islemTarihi']) ?? _tarihOku(veri['eklemeTarihi']);
    return Varlik(
      id: id,
      sembol: (veri['sembol'] ?? '').toString().trim().toUpperCase(),
      tur: VarlikTuru.metindenBul(veri['tur']),
      adet: sayiyaCevir(veri['adet']),
      alisFiyati: sayiyaCevir(veri['alisFiyati']),
      islemTarihi: tarih,
    );
  }

  /// Firestore'a yazılacak alanlar.
  Map<String, dynamic> haritaya() => {
    'sembol': sembol,
    'tur': tur.name,
    'adet': adet,
    'alisFiyati': alisFiyati,
    if (islemTarihi != null) 'islemTarihi': islemTarihi!.toIso8601String(),
  };

  /// Toplam maliyet = adet × alış fiyatı.
  double get toplamMaliyet => adet * alisFiyati;

  /// Fiyat listelerinde kullanılan anahtar, ör. "kripto:BTC".
  String get fiyatAnahtari => '${tur.name}:$sembol';

  static DateTime? _tarihOku(dynamic deger) {
    if (deger is String) return DateTime.tryParse(deger);
    // Firestore Timestamp nesnesi gelirse (toDate metodu var).
    try {
      if (deger != null) return (deger as dynamic).toDate() as DateTime;
    } catch (_) {}
    return null;
  }
}
