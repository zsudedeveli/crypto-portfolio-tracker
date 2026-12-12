# asap — Portföy Takip

Kripto, BIST hissesi, döviz ve altın varlıklarını tek yerde takip etmek için
Flutter ile yazılmış bir mobil uygulama.

> **Bu uygulama yatırım tavsiyesi vermez; veriler bilgi amaçlıdır.**
> Uygulamada al/sat önerisi, tahmin veya sinyal yoktur. Yalnızca kullanıcının
> girdiği varlıkları ve herkese açık piyasa verilerini gösterir.

## Özellikler

- **Portföy:** varlık ekleme, düzenleme, silme; toplam değer, maliyet, kâr/zarar.
- **Piyasa:** kripto fiyatları (Binance), BIST 100, döviz ve gram altın (TCMB EVDS),
  BIST hisse kapanışları (EODHD), favoriler, fiyat grafikleri.
- **Analiz:** varlık ve tür dağılımı, getiri sıralaması, portföy değer geçmişi,
  TÜFE'ye göre reel getiri.
- **Haberler:** TCMB basın duyuruları ve PPK kararları (TCMB RSS akışları).
- **Ayarlar:** profil, tema, para birimi (TL/USD), bildirim tercihi, gizlilik
  metni, çıkış ve hesabı silme.
- Üç tema: Zümrüt (varsayılan, koyu zümrüt ve altın), Açık ve Koyu; ayrıca
  telefonun açık/koyu moduna uyan "Sistem" seçeneği. Seçim telefonda saklanır.
- Türkçe arayüz, her ana ekranda yasal uyarı.

## Ekran görüntüleri

Ekran görüntüsü testlerinin ürettiği görüntüler (sahte verilerle):

| Zümrüt | Açık | Koyu |
|---|---|---|
| ![Zümrüt](test/golden/goldens/zumrut_ana_piyasa.png) | ![Açık](test/golden/goldens/acik_ana_piyasa.png) | ![Koyu](test/golden/goldens/koyu_ana_piyasa.png) |

## Mimari

```
lib/
├── main.dart, app.dart     Uygulamanın başlangıcı, tema, giriş yönlendirmesi
├── screens/                Ekranlar (portföy, piyasa, analiz, haberler, ayarlar, giriş/kayıt)
├── widgets/                Tekrar kullanılan parçalar (grafikler, kartlar, uyarı notu)
├── providers/              Riverpod durum yönetimi (ekran ile servis arasındaki katman)
├── services/               Dış dünya: Firebase, Binance, TCMB EVDS, EODHD, TCMB RSS
├── models/                 Veri sınıfları (Varlik, piyasa verisi, Duyuru)
├── utils/                  Saf hesaplamalar (kâr/zarar, reel getiri, biçimlendirme)
├── metinler/               Uzun metinler (gizlilik metni)
├── config/                 API anahtarlarının okunması (.env'den)
└── theme/                  Renkler ve tema
```

Akış: **ekran → provider → servis → API / Firestore**. Hesaplamalar `utils/`
içinde, arayüzden bağımsız olduğu için kolayca test edilir.

## Kurulum

1. Flutter'ı güncelle (Riverpod 3 için Flutter 3.47 veya üstü gerekir):
   ```bash
   flutter upgrade
   flutter pub get
   ```
2. Firebase'i bağla. Bu komut `lib/firebase_options.dart` dosyasını üretir
   (dosya `.gitignore`'da, GitHub'a gitmez):
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   Firebase konsolunda **Authentication → E-posta/Şifre** ve **Firestore**'u aç.
3. Firestore güvenlik kurallarını yükle: Firebase konsolunda
   **Firestore → Kurallar (Rules)** sekmesini aç, `firestore.rules`
   dosyasının içeriğini yapıştır ve **Yayınla**'ya bas.
4. API anahtarları: `.env.example` dosyasını `.env` adıyla kopyala ve
   anahtarlarını yaz. `.env` GitHub'a gitmez.
5. Çalıştır:
   ```bash
   flutter run --dart-define-from-file=.env
   ```

Not: `--dart-define` ile verilen anahtarlar uygulama dosyasının içine gömülür.
Yayında anahtarları tamamen gizlemek için ileride bir sunucu (ör. Cloud
Functions) üzerinden istek atmak gerekir.

## Kullanılan veri kaynakları

| Kaynak | Ne için | Not |
|---|---|---|
| Binance genel API | Kripto fiyatları | Anahtar gerekmez |
| TCMB EVDS | BIST 100, döviz, gram altın, TÜFE | Ücretsiz anahtar, evds2.tcmb.gov.tr |
| EODHD (ücretsiz plan) | BIST hisse gün sonu kapanışları | Günlük istek sınırı var; ticari kullanım ve yeniden yayın şartlarını kontrol et |
| TCMB RSS | Basın duyuruları, PPK kararları | Kaynak gösterilerek kullanılabilir; ticari kullanım TCMB'nin yazılı iznine tabidir |

İzinsiz veri kazıma (scraping) yapılmaz. Uygulamayı ticari olarak yayımlamadan
önce her kaynağın güncel kullanım şartlarını yeniden okuyun.

## Testler

```bash
flutter analyze
flutter test
```

`test/golden/` altındaki testler her ekranın üç temadaki görüntüsünü
`test/golden/goldens/` içindeki PNG'lerle piksel piksel karşılaştırır.
Zümrüt görüntüleri temalar eklenmeden önceki sürümden alındı, yani Zümrüt'ün
görünüşü değişirse test kırılır. Yazı çizimi işletim sistemine göre biraz
değiştiği için bu testler yalnızca Linux'ta çalışır, diğer sistemlerde
atlanır. Bilerek bir görünüm değiştirdiysen görüntüleri yenile:

```bash
flutter test --update-goldens test/golden
```

Firestore kurallarının testi (Java ve Node.js gerekir):

```bash
cd firestore_kural_testi
npm install
npm test
```

## Belgeler

- [Yayın talimatları](docs/YAYIN.md): imzalama, sürüm, Play Store'a hazırlık
- [Gizlilik metni taslağı (KVKK)](docs/GIZLILIK.md): yayından önce bir uzmana kontrol ettirilmelidir
