/// TCMB'nin yayımladığı bir duyuru (basın duyurusu ya da PPK kararı).
class Duyuru {
  const Duyuru({
    required this.baslik,
    required this.baglanti,
    required this.tarih,
    required this.kategori,
  });

  final String baslik;

  /// Duyurunun TCMB sitesindeki tam adresi.
  final Uri baglanti;

  /// Yayın tarihi. Akışta okunamadıysa null.
  final DateTime? tarih;

  final DuyuruKategorisi kategori;
}

enum DuyuruKategorisi {
  basin('Basın duyurusu', 'Basin+Duyurulari'),
  ppk('PPK kararı', 'PPK+Kararlari');

  const DuyuruKategorisi(this.etiket, this.rssAdi);

  final String etiket;

  /// TCMB RSS adresinin son parçası.
  final String rssAdi;
}
