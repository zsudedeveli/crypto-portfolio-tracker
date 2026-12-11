// API anahtarları kodun içine YAZILMAZ. Çalıştırırken .env dosyasından
// okunur:
//
//   flutter run --dart-define-from-file=.env
//
// .env dosyası .gitignore'da olduğu için GitHub'a gitmez.
// Örnek için .env.example dosyasına bak.
//
// Önemli: Bu yöntem anahtarı repodan uzak tutar ama derlenmiş APK'nın
// içine yine de girer; kararlı biri APK'yı açıp anahtarı bulabilir.
// Uygulama mağazaya çıkacaksa anahtarları bir sunucuda (ör. Firebase
// Cloud Functions) tutup isteği oradan yapmak daha güvenlidir.

const evdsAnahtari = String.fromEnvironment('EVDS_API_KEY');
const eodhdAnahtari = String.fromEnvironment('EODHD_API_KEY');
