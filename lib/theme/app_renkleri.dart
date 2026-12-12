import 'package:flutter/material.dart';

/// Uygulamanın bütün renkleri tek yerde, her tema için ayrı bir takım.
///
/// Ekranlar renkleri sabit olarak değil, seçili temadan okur:
///
///     Text('Merhaba', style: TextStyle(color: context.renk.baslik));
///
/// Bir rengi değiştirmek istersen sadece bu dosyayı değiştirmen yeterli.
@immutable
class AsapRenkleri extends ThemeExtension<AsapRenkleri> {
  const AsapRenkleri({
    required this.arkaPlan,
    required this.kart,
    required this.cerceve,
    required this.vurgu,
    required this.vurguUstuYazi,
    required this.baslik,
    required this.yazi,
    required this.soluk,
    required this.cokSoluk,
    required this.pasifButon,
    required this.kar,
    required this.zarar,
    required this.hata,
    required this.dilimler,
    required this.digerDilim,
  });

  /// Ekran zemini.
  final Color arkaPlan;

  /// Kart, menü ve alt gezinme çubuğu zemini.
  final Color kart;

  /// İnce kenarlıklar ve ayırıcılar.
  final Color cerceve;

  /// Vurgu rengi: seçili sekme, butonlar, bağlantılar.
  final Color vurgu;

  /// Vurgu renkli zeminin üstündeki yazı.
  final Color vurguUstuYazi;

  /// En belirgin yazı (başlıklar).
  final Color baslik;

  /// Normal yazı, form içi yazı.
  final Color yazi;

  /// İkincil yazı ve ikonlar.
  final Color soluk;

  /// Pasif ya da ipucu yazısı.
  final Color cokSoluk;

  /// Tıklanamaz buton zemini.
  final Color pasifButon;

  /// Kâr / yükseliş rengi.
  final Color kar;

  /// Zarar / düşüş rengi.
  final Color zarar;

  /// Hata ve tehlikeli işlem rengi (hesap silme, hatalı alan).
  final Color hata;

  /// Pasta grafik dilimleri; birbirinden ayırt edilir.
  final List<Color> dilimler;

  /// Pasta grafikteki "Diğer" dilimi.
  final Color digerDilim;

  /// Zümrüt: koyu zümrüt yeşil zemin ve altın vurgu. Varsayılan tema.
  /// Bu değerler temalar eklenmeden önceki renklerin birebir aynısıdır.
  static const zumrut = AsapRenkleri(
    arkaPlan: Color(0xFF064E3B), // koyu zümrüt yeşil
    kart: Color(0xFF065F46), // kart ve menü zemini
    cerceve: Color(0xFF047857), // ince kenarlıklar
    vurgu: Color(0xFFF5C518), // altın
    vurguUstuYazi: Color(0xFF1A1200), // altın buton üstündeki yazı
    baslik: Color(0xFFECFDF5),
    yazi: Color(0xFFA7F3D0),
    soluk: Color(0xFF6EE7B7),
    cokSoluk: Color(0xFF4A7A6A),
    pasifButon: Color(0xFF2D5A45),
    kar: Color(0xFFF5C518), // kâr altınla gösterilir
    zarar: Color(0xFFA7F3D0), // zarar açık yeşille gösterilir
    hata: Color(0xFFFF5252), // Colors.redAccent
    dilimler: [
      Color(0xFFF5C518),
      Color(0xFF34D399),
      Color(0xFFFCD34D),
      Color(0xFFA7F3D0),
      Color(0xFF10B981),
    ],
    digerDilim: Color(0xFF4A7A6A),
  );

  /// Açık: beyaz ve açık gri zemin, koyu gri yazı, mavi vurgu.
  static const acik = AsapRenkleri(
    arkaPlan: Color(0xFFF5F5F5),
    kart: Color(0xFFFFFFFF),
    cerceve: Color(0xFFE0E0E0),
    vurgu: Color(0xFF1565C0),
    vurguUstuYazi: Color(0xFFFFFFFF),
    baslik: Color(0xFF212121),
    yazi: Color(0xFF424242),
    soluk: Color(0xFF616161),
    cokSoluk: Color(0xFF8A8A8A),
    pasifButon: Color(0xFFBDBDBD),
    kar: Color(0xFF2E7D32),
    zarar: Color(0xFFC62828),
    hata: Color(0xFFC62828),
    dilimler: [
      Color(0xFF1565C0),
      Color(0xFF2E7D32),
      Color(0xFFEF6C00),
      Color(0xFF6A1B9A),
      Color(0xFF00838F),
    ],
    digerDilim: Color(0xFF9E9E9E),
  );

  /// Koyu: #121212 zemin, açık gri yazı, açık mavi vurgu.
  static const koyu = AsapRenkleri(
    arkaPlan: Color(0xFF121212),
    kart: Color(0xFF1E1E1E),
    cerceve: Color(0xFF333333),
    vurgu: Color(0xFF64B5F6),
    vurguUstuYazi: Color(0xFF0D1B2A),
    baslik: Color(0xFFF5F5F5),
    yazi: Color(0xFFE0E0E0),
    soluk: Color(0xFFB0B0B0),
    cokSoluk: Color(0xFF757575),
    pasifButon: Color(0xFF424242),
    kar: Color(0xFF66BB6A),
    zarar: Color(0xFFEF5350),
    hata: Color(0xFFEF5350),
    dilimler: [
      Color(0xFF64B5F6),
      Color(0xFF81C784),
      Color(0xFFFFB74D),
      Color(0xFFBA68C8),
      Color(0xFF4DD0E1),
    ],
    digerDilim: Color(0xFF757575),
  );

  @override
  AsapRenkleri copyWith({
    Color? arkaPlan,
    Color? kart,
    Color? cerceve,
    Color? vurgu,
    Color? vurguUstuYazi,
    Color? baslik,
    Color? yazi,
    Color? soluk,
    Color? cokSoluk,
    Color? pasifButon,
    Color? kar,
    Color? zarar,
    Color? hata,
    List<Color>? dilimler,
    Color? digerDilim,
  }) {
    return AsapRenkleri(
      arkaPlan: arkaPlan ?? this.arkaPlan,
      kart: kart ?? this.kart,
      cerceve: cerceve ?? this.cerceve,
      vurgu: vurgu ?? this.vurgu,
      vurguUstuYazi: vurguUstuYazi ?? this.vurguUstuYazi,
      baslik: baslik ?? this.baslik,
      yazi: yazi ?? this.yazi,
      soluk: soluk ?? this.soluk,
      cokSoluk: cokSoluk ?? this.cokSoluk,
      pasifButon: pasifButon ?? this.pasifButon,
      kar: kar ?? this.kar,
      zarar: zarar ?? this.zarar,
      hata: hata ?? this.hata,
      dilimler: dilimler ?? this.dilimler,
      digerDilim: digerDilim ?? this.digerDilim,
    );
  }

  /// Tema değişirken renkler yumuşakça geçsin.
  @override
  AsapRenkleri lerp(covariant AsapRenkleri? diger, double t) {
    if (diger == null) return this;
    Color k(Color a, Color b) => Color.lerp(a, b, t)!;
    return AsapRenkleri(
      arkaPlan: k(arkaPlan, diger.arkaPlan),
      kart: k(kart, diger.kart),
      cerceve: k(cerceve, diger.cerceve),
      vurgu: k(vurgu, diger.vurgu),
      vurguUstuYazi: k(vurguUstuYazi, diger.vurguUstuYazi),
      baslik: k(baslik, diger.baslik),
      yazi: k(yazi, diger.yazi),
      soluk: k(soluk, diger.soluk),
      cokSoluk: k(cokSoluk, diger.cokSoluk),
      pasifButon: k(pasifButon, diger.pasifButon),
      kar: k(kar, diger.kar),
      zarar: k(zarar, diger.zarar),
      hata: k(hata, diger.hata),
      dilimler: [
        for (var i = 0; i < dilimler.length; i++)
          k(dilimler[i], diger.dilimler[i % diger.dilimler.length]),
      ],
      digerDilim: k(digerDilim, diger.digerDilim),
    );
  }
}

/// `context.renk` ile seçili temanın renklerine ulaşılır.
/// Tema bulunamazsa (örneğin testlerde) Zümrüt kullanılır.
extension RenkErisimi on BuildContext {
  AsapRenkleri get renk =>
      Theme.of(this).extension<AsapRenkleri>() ?? AsapRenkleri.zumrut;
}
