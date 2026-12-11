// Firebase Auth hata kodlarını Türkçe, anlaşılır mesajlara çevirir.
// Kodlar: https://firebase.google.com/docs/auth/admin/errors

String authHataMesaji(String kod) {
  switch (kod) {
    case 'invalid-email':
      return 'E-posta adresi geçerli görünmüyor.';
    case 'user-disabled':
      return 'Bu hesap devre dışı bırakılmış.';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
    case 'INVALID_LOGIN_CREDENTIALS':
      // Güvenlik için hangisinin yanlış olduğunu söylemiyoruz.
      return 'E-posta ya da şifre hatalı.';
    case 'email-already-in-use':
      return 'Bu e-postayla zaten bir hesap var. Giriş yapmayı dene.';
    case 'weak-password':
      return 'Şifre çok zayıf. Daha uzun ve karışık bir şifre seç.';
    case 'too-many-requests':
      return 'Çok fazla deneme yapıldı. Biraz bekleyip tekrar dene.';
    case 'network-request-failed':
      return 'İnternet bağlantısı yok gibi görünüyor.';
    case 'operation-not-allowed':
      return 'E-posta ile giriş Firebase konsolunda kapalı. '
          'Authentication > Sign-in method bölümünden aç.';
    case 'requires-recent-login':
      return 'Bu işlem için yeniden giriş yapman gerekiyor.';
    case 'missing-email':
      return 'Lütfen e-posta adresini yaz.';
  }
  return 'Bir hata oluştu ($kod). Lütfen tekrar dene.';
}

/// Basit e-posta biçim kontrolü. Hata varsa mesaj, yoksa null.
String? epostaDogrula(String? deger) {
  final e = (deger ?? '').trim();
  if (e.isEmpty) return 'E-posta boş olamaz';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)) {
    return 'E-posta adresi geçerli görünmüyor';
  }
  return null;
}

/// Şifre kuralları: en az 8 karakter, 1 büyük harf, 1 rakam.
({bool uzunluk, bool buyukHarf, bool rakam}) sifreKriterleri(String s) => (
  uzunluk: s.length >= 8,
  buyukHarf: RegExp(r'[A-ZÇĞİÖŞÜ]').hasMatch(s),
  rakam: RegExp(r'[0-9]').hasMatch(s),
);

/// Gün/ay/yıl geçerli bir tarih mi (ör. 31 Şubat değil) ve gelecekte
/// değil mi? Hata varsa mesaj, yoksa null.
String? dogumTarihiDogrula(int? gun, int? ay, int? yil, {DateTime? bugun}) {
  if (gun == null || ay == null || yil == null) return 'Doğum tarihini seç';
  final t = DateTime(yil, ay, gun);
  if (t.day != gun || t.month != ay) return 'Bu tarih takvimde yok';
  if (t.isAfter(bugun ?? DateTime.now())) {
    return 'Doğum tarihi gelecekte olamaz';
  }
  return null;
}
