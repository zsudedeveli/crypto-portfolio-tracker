// Form doğrulama kuralları. Hata varsa Türkçe mesaj, yoksa null döner.
import 'bicim.dart';

/// Sembol: 1–10 karakter, yalnızca harf ve rakam.
String? sembolDogrula(String? deger) {
  final s = (deger ?? '').trim();
  if (s.isEmpty) return 'Sembol boş olamaz';
  if (s.length > 10) return 'Sembol en fazla 10 karakter olabilir';
  if (!RegExp(r'^[A-Za-z0-9]+$').hasMatch(s)) {
    return 'Sembolde yalnızca harf ve rakam olabilir';
  }
  return null;
}

/// Pozitif sayı (adet ya da fiyat). Çok büyük değerleri de reddeder.
String? pozitifSayiDogrula(String? deger, {String alan = 'Değer'}) {
  final sayi = kullaniciSayisi(deger ?? '');
  if (sayi == null) return '$alan için geçerli bir sayı yaz';
  if (sayi <= 0) return '$alan sıfırdan büyük olmalı';
  if (sayi > 1e12) return '$alan çok büyük görünüyor';
  return null;
}
