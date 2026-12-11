// Giriş, kayıt, şifre sıfırlama ve e-posta doğrulama işlemleri.
//
// Kayıtta kullanıcının ad, soyad ve doğum tarihi Firestore'da
// users/{uid} belgesine yazılır (yalnızca o kullanıcı okuyabilir;
// kurallar 8. aşamada firestore.rules dosyasında).
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../utils/auth_hatalari.dart';
import 'hesap_servisi.dart';
import 'portfoy_servisi.dart';

/// Ekranda gösterilecek Türkçe mesajı taşıyan hata.
class AuthHatasi implements Exception {
  const AuthHatasi(this.mesaj);
  final String mesaj;
  @override
  String toString() => mesaj;
}

class AuthServisi {
  AuthServisi({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance {
    // Doğrulama ve şifre sıfırlama e-postaları Türkçe gelsin.
    _auth.setLanguageCode('tr');
  }

  final FirebaseAuth _auth;

  User? get kullanici => _auth.currentUser;

  Future<void> girisYap(String eposta, String sifre) => _calistir(
    () =>
        _auth.signInWithEmailAndPassword(email: eposta.trim(), password: sifre),
  );

  /// Hesap açar, profil bilgisini kaydeder ve doğrulama e-postası yollar.
  /// Kullanıcı giriş yapmış olarak kalır; uygulama onu e-posta doğrulama
  /// ekranına yönlendirir.
  Future<void> kayitOl({
    required String ad,
    required String soyad,
    required String eposta,
    required String sifre,
    required DateTime dogumTarihi,
  }) async {
    final sonuc = await _calistir(
      () => _auth.createUserWithEmailAndPassword(
        email: eposta.trim(),
        password: sifre,
      ),
    );
    final user = sonuc.user!;
    await user.updateDisplayName('${ad.trim()} ${soyad.trim()}');

    if (PortfoyServisi.firestoreDestekleniyor) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'ad': ad.trim(),
        'soyad': soyad.trim(),
        'dogumTarihi': dogumTarihi.toIso8601String().substring(0, 10),
        'olusturmaTarihi': FieldValue.serverTimestamp(),
        // Kullanıcının kayıtta "yatırım tavsiyesi değildir" uyarısını
        // onayladığının kaydı.
        'uyariOnaylandi': true,
      });
    }
    await dogrulamaEpostasiGonder();
  }

  Future<void> dogrulamaEpostasiGonder() =>
      _calistir(() async => _auth.currentUser?.sendEmailVerification());

  /// Kullanıcı bilgisini sunucudan tazeler (e-postayı doğruladı mı?).
  Future<bool> dogrulandiMi() async {
    await _calistir(() async => _auth.currentUser?.reload());
    return _auth.currentUser?.emailVerified ?? false;
  }

  /// Şifre sıfırlama bağlantısı yollar. Firebase, güvenlik için o
  /// e-postada hesap olup olmadığını söylemez.
  Future<void> sifreSifirla(String eposta) =>
      _calistir(() => _auth.sendPasswordResetEmail(email: eposta.trim()));

  Future<void> cikisYap() => _auth.signOut();

  /// Hesabı ve bütün verileri kalıcı olarak siler.
  ///
  /// Firebase, hesap silmeden önce kullanıcının yakın zamanda giriş
  /// yapmasını ister; bu yüzden önce şifreyle yeniden doğrulanır. Sonra
  /// Firestore verileri, en son da hesabın kendisi silinir.
  Future<void> hesabiSil(String sifre) async {
    final user = _auth.currentUser;
    final eposta = user?.email;
    if (user == null || eposta == null) {
      throw const AuthHatasi('Oturum bulunamadı. Lütfen yeniden giriş yap.');
    }
    await _calistir(
      () => user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: eposta, password: sifre),
      ),
    );
    if (PortfoyServisi.firestoreDestekleniyor) {
      await _calistir(() => HesapServisi(user.uid).verileriSil());
    }
    await _calistir(() => user.delete());
  }

  /// Firebase hatasını Türkçe mesajlı [AuthHatasi]'na çevirir.
  Future<T> _calistir<T>(Future<T> Function() islem) async {
    try {
      return await islem();
    } on FirebaseAuthException catch (e) {
      throw AuthHatasi(authHataMesaji(e.code));
    } on FirebaseException catch (e) {
      throw AuthHatasi(PortfoyServisi.hataMesaji(e));
    }
  }
}
