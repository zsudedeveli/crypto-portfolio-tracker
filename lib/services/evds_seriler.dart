// TCMB EVDS seri kodları tek yerde.
//
// DİKKAT: EVDS 2025'te yeni adrese (evds3) taşındı. Aşağıdaki kodları
// internetten doğrulayamadım; kendi anahtarınla ilk denemede bir seri
// "bulunamadı" derse EVDS sitesinde seriyi arayıp kodu buradan düzelt.
// Seri listesi: https://evds3.tcmb.gov.tr (Veri > ilgili konu > seri kodu)

class EvdsSeri {
  const EvdsSeri(this.kod, this.ad, {this.birim = '₺'});

  /// EVDS seri kodu, ör. "TP.DK.USD.A".
  final String kod;

  /// Ekranda görünen ad.
  final String ad;

  /// Değerin birimi ('₺' ya da 'puan').
  final String birim;
}

class EvdsSerileri {
  EvdsSerileri._();

  // Döviz alış kurları (TCMB gösterge, günlük).
  static const usd = EvdsSeri('TP.DK.USD.A', 'ABD Doları');
  static const eur = EvdsSeri('TP.DK.EUR.A', 'Euro');
  static const gbp = EvdsSeri('TP.DK.GBP.A', 'İngiliz Sterlini');

  // Altın (gram, ₺). Doğrulanmadı.
  static const gramAltin = EvdsSeri('TP.MK.KUL.YTL', 'Gram altın');

  // BIST 100 endeksi kapanışı. Doğrulanmadı.
  static const bist100 = EvdsSeri('TP.MK.F.BILESIK', 'BIST 100', birim: 'puan');

  // Tüketici fiyat endeksi (TÜFE, 2003=100, aylık). 6. aşamada reel
  // getiri için kullanılacak. Doğrulanmadı.
  static const tufe = EvdsSeri('TP.FG.J0', 'TÜFE (2003=100)', birim: 'puan');

  /// Piyasa ekranındaki "BIST ve kurlar" listesi.
  static const gostergeler = [bist100, usd, eur, gbp, gramAltin];

  /// Portföyde döviz türü için desteklenen semboller.
  static const dovizler = {'USD': usd, 'EUR': eur, 'GBP': gbp};
}
