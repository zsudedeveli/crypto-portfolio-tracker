# Android yayın (release) sürümü nasıl hazırlanır

Bu adımlar Windows içindir; macOS/Linux'ta da aynıdır, yalnızca dosya
yolları değişir.

## 1. Hazırlık

```
flutter upgrade
flutter pub get
flutter analyze
flutter test
```

Proje Flutter 3.47 veya daha yenisini ister (Riverpod 3 yüzünden).

Kök klasörde `.env` dosyası olmalı (`.env.example` dosyasını kopyalayıp
anahtarlarını yaz). Bu dosya repoya girmez.

## 2. İmza anahtarı (bir kez yapılır)

Google Play, uygulamanın her sürümünün aynı anahtarla imzalanmasını ister.
Anahtarı kaybedersen uygulamayı güncelleyemezsin; güvenli bir yere yedekle.

```
keytool -genkey -v -keystore C:\Users\<kullanici>\upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

`keytool` Java ile gelir. Bulunamazsa Android Studio'nun JDK klasöründeki
`bin` içinden çalıştır (ör. `C:\Program Files\Android\Android Studio\jbr\bin`).

Anahtar dosyasını **proje klasörünün dışında** tut.

## 3. key.properties

`android/key.properties` dosyasını oluştur (`.gitignore`'da, repoya girmez):

```
storePassword=<anahtar deposu şifren>
keyPassword=<anahtar şifren>
keyAlias=upload
storeFile=C:/Users/<kullanici>/upload-keystore.jks
```

Bu dosya yoksa release sürümü debug anahtarıyla imzalanır; o sürüm yalnızca
kendi telefonunda denemek içindir, Play Store kabul etmez.

## 4. Sürüm numarası

`pubspec.yaml` içindeki `version: 1.0.0+1` satırı: `1.0.0` kullanıcının
gördüğü sürüm, `+1` Play Store'un istediği sayı. Her yüklemede `+` sonrasını
bir artır.

## 5. Derleme

Play Store'a yüklemek için (AAB):

```
flutter build appbundle --release --dart-define-from-file=.env
```

Çıktı: `build/app/outputs/bundle/release/app-release.aab`

Telefonuna doğrudan kurup denemek için (APK):

```
flutter build apk --release --dart-define-from-file=.env
flutter install
```

Çıktı: `build/app/outputs/flutter-apk/app-release.apk`

`--dart-define-from-file=.env` unutulursa EVDS ve EODHD verileri gelmez.

İsteğe bağlı: `--obfuscate --split-debug-info=build/debug-info` ekleyerek
kodu okunması zor hale getirebilirsin. Bu, anahtarları gizlemez; anahtarlar
yine APK'nın içindedir. Gerçek koruma için istekleri bir sunucu (ör. Firebase
Cloud Functions) üzerinden yapmak gerekir.

## 6. Yayından önce kontrol listesi

- [ ] `firestore.rules` Firebase konsolunda yayınlandı.
- [ ] `docs/GIZLILIK.md` dolduruldu, bir uzmana gösterildi ve herkesin
      açabileceği bir adreste yayınlandı (Play Console gizlilik politikası
      adresi ister).
- [ ] Play Console'daki "Veri güvenliği" formu, gizlilik metniyle uyumlu
      dolduruldu.
- [ ] EODHD ve GNews/TCMB gibi kaynakların kullanım şartları, uygulamanın
      yayınlanma biçimine (ücretsiz/ticari) uygun.
- [ ] Release APK gerçek bir telefonda denendi: giriş, portföy, piyasa,
      analiz, ayarlar ve hesap silme.

## Uygulama kimliğini (paket adını) değiştirmek

Şu an `com.asap.asap`. Değiştirmek istersen:

1. `android/app/build.gradle.kts` içinde `namespace` ve `applicationId`.
2. `android/app/src/main/kotlin/...` altındaki klasör yolu ve
   `MainActivity.kt` dosyasının ilk satırındaki `package`.
3. Firebase konsolunda yeni paket adıyla Android uygulaması ekle ve
   `flutterfire configure` komutunu yeniden çalıştır.

Play Store'a bir kez yüklendikten sonra paket adı değiştirilemez.

## Simge ve açılış ekranı

Görseller `assets/simge/` içinde. Değiştirdikten sonra:

```
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```
