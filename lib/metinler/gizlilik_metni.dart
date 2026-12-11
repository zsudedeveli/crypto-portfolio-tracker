// Gizlilik ve KVKK aydınlatma metni TASLAĞI.
//
// Bu metin bir başlangıç taslağıdır, hukuki danışmanlık değildir.
// Uygulama yayınlanmadan önce bir uzmana kontrol ettirilmeli ve köşeli
// parantezli yerler doldurulmalıdır. Aynı metin docs/GIZLILIK.md
// dosyasında da var; birini değiştirirsen ötekini de güncelle.
const gizlilikBasligi = 'Gizlilik ve KVKK Aydınlatma Metni (taslak)';

const gizlilikBolumleri = <(String, String)>[
  (
    'Veri sorumlusu',
    'Bu uygulamayı geliştiren [Ad Soyad], 6698 sayılı Kişisel Verilerin '
        'Korunması Kanunu ("KVKK") kapsamında veri sorumlusudur. İletişim: '
        '[e-posta adresi].',
  ),
  (
    'Hangi verileri işliyoruz?',
    '• Hesap bilgileri: e-posta adresi, ad, soyad, doğum tarihi.\n'
        '• Portföy bilgileri: eklediğin varlıkların sembolü, türü, adedi, '
        'alış fiyatı ve işlem tarihi; portföyünün günlük toplam değeri.\n'
        '• Tercihler: favori listen ve bildirim tercihin.\n'
        '• Yalnızca telefonunda kalanlar: para birimi ayarı ve hisse '
        'fiyatlarının geçici kopyası.',
  ),
  (
    'Neden işliyoruz?',
    'Hesabını oluşturmak ve giriş yapabilmeni sağlamak, portföyünü '
        'kaydedip sana göstermek, kâr/zarar ve reel getiri gibi hesapları '
        'yapmak için. Verilerin reklam, profilleme ya da satış için '
        'kullanılmaz.',
  ),
  (
    'Hukuki sebep',
    'Uygulamayı kullanabilmen için gerekli olması (KVKK m. 5/2-c, '
        'sözleşmenin kurulması ve ifası). [Uzman kontrolü: doğum tarihi '
        'gibi zorunlu olmayan alanlar için ayrı bir dayanak gerekip '
        'gerekmediği.]',
  ),
  (
    'Kimlere aktarılıyor?',
    'Veriler Google LLC\'nin Firebase hizmetlerinde (Firebase '
        'Authentication ve Cloud Firestore) saklanır; bu sunucular yurt '
        'dışında olabilir. [Uzman kontrolü: KVKK m. 9 kapsamında yurt '
        'dışına aktarım dayanağı.] Fiyat almak için Binance, TCMB EVDS ve '
        'EODHD\'ye yalnızca sembol ve tarih gönderilir; bu isteklerle '
        'kişisel bilgin paylaşılmaz, ancak bu hizmetler telefonunun IP '
        'adresini görebilir.',
  ),
  (
    'Ne kadar süre saklanıyor?',
    'Hesabın açık kaldığı sürece. Ayarlar > Hesabımı sil ile hesabını '
        've Firestore\'daki bütün verilerini kalıcı olarak silebilirsin.',
  ),
  (
    'Hakların (KVKK m. 11)',
    'Verilerinin işlenip işlenmediğini öğrenme, bilgi isteme, amacına '
        'uygun kullanılıp kullanılmadığını öğrenme, aktarıldığı kişileri '
        'bilme, düzeltilmesini, silinmesini isteme, itiraz etme ve zarara '
        'uğradıysan giderilmesini isteme hakların vardır. Başvuru için: '
        '[e-posta adresi].',
  ),
  (
    'Yatırım tavsiyesi değildir',
    'Bu uygulama yatırım tavsiyesi vermez; veriler bilgi amaçlıdır.',
  ),
];
