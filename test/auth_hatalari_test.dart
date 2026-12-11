// Giriş/kayıt yardımcılarının birim testleri.
import 'package:asap/utils/auth_hatalari.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('bilinen hata kodları Türkçe mesaja çevrilir', () {
    expect(authHataMesaji('email-already-in-use'), contains('zaten'));
    expect(authHataMesaji('invalid-credential'), 'E-posta ya da şifre hatalı.');
    expect(authHataMesaji('wrong-password'), 'E-posta ya da şifre hatalı.');
    expect(authHataMesaji('bilinmeyen'), contains('bilinmeyen'));
  });

  test('e-posta doğrulama', () {
    expect(epostaDogrula('sude@ornek.com'), isNull);
    expect(epostaDogrula(''), isNotNull);
    expect(epostaDogrula('sude@ornek'), isNotNull);
    expect(epostaDogrula('sude ornek.com'), isNotNull);
  });

  test('şifre kuralları Türkçe büyük harfi de tanır', () {
    final zayif = sifreKriterleri('abc');
    expect(zayif.uzunluk || zayif.buyukHarf || zayif.rakam, isFalse);
    final guclu = sifreKriterleri('Şifre2026');
    expect(guclu.uzunluk && guclu.buyukHarf && guclu.rakam, isTrue);
  });

  test('doğum tarihi takvimde olmalı ve gelecekte olmamalı', () {
    final bugun = DateTime(2026, 12, 11);
    expect(dogumTarihiDogrula(15, 6, 2004, bugun: bugun), isNull);
    expect(dogumTarihiDogrula(31, 2, 2004, bugun: bugun), isNotNull);
    expect(dogumTarihiDogrula(1, 1, 2030, bugun: bugun), isNotNull);
    expect(dogumTarihiDogrula(null, 1, 2000, bugun: bugun), isNotNull);
  });
}
