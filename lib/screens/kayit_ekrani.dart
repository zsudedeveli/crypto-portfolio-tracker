// Kayıt ekranı: ad, soyad, doğum tarihi, e-posta, şifre ve
// "yatırım tavsiyesi değildir" onayı.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/portfoy_providerlari.dart';
import '../services/auth_servisi.dart';
import '../theme/app_renkleri.dart';
import '../utils/auth_hatalari.dart';
import '../widgets/ortak.dart';

class KayitEkrani extends ConsumerStatefulWidget {
  const KayitEkrani({super.key});

  @override
  ConsumerState<KayitEkrani> createState() => _KayitEkraniState();
}

class _KayitEkraniState extends ConsumerState<KayitEkrani> {
  final adController = TextEditingController();
  final soyadController = TextEditingController();
  final emailController = TextEditingController();
  final sifreController = TextEditingController();
  final sifreTekrarController = TextEditingController();

  int? secilenGun;
  int? secilenYil;
  String? secilenAy;

  bool k1 = false;
  bool k2 = false;
  bool k3 = false;
  bool sifreGoster = false;
  bool sifreTekrarGoster = false;
  bool uyariOnay = false;
  bool bekliyor = false;

  @override
  void dispose() {
    for (final c in [
      adController,
      soyadController,
      emailController,
      sifreController,
      sifreTekrarController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  final List<String> aylar = [
    'Ocak',
    'Şubat',
    'Mart',
    'Nisan',
    'Mayıs',
    'Haziran',
    'Temmuz',
    'Ağustos',
    'Eylül',
    'Ekim',
    'Kasım',
    'Aralık',
  ];

  void sifreKontrol(String v) {
    final k = sifreKriterleri(v);
    setState(() {
      k1 = k.uzunluk;
      k2 = k.buyukHarf;
      k3 = k.rakam;
    });
  }

  Future<void> kayitOl() async {
    if (adController.text.trim().isEmpty ||
        soyadController.text.trim().isEmpty) {
      _hataGoster('Ad ve soyad boş bırakılamaz');
      return;
    }
    final ay = secilenAy == null ? null : aylar.indexOf(secilenAy!) + 1;
    final tarihHatasi = dogumTarihiDogrula(secilenGun, ay, secilenYil);
    if (tarihHatasi != null) {
      _hataGoster(tarihHatasi);
      return;
    }
    final epostaHatasi = epostaDogrula(emailController.text);
    if (epostaHatasi != null) {
      _hataGoster(epostaHatasi);
      return;
    }
    if (!k1 || !k2 || !k3) {
      _hataGoster('Şifre kurallarını sağlamıyor');
      return;
    }
    if (sifreController.text != sifreTekrarController.text) {
      _hataGoster('Şifreler eşleşmiyor');
      return;
    }
    if (!uyariOnay) {
      _hataGoster('Devam etmek için uyarıyı onaylaman gerekiyor');
      return;
    }

    setState(() => bekliyor = true);
    final servis = ref.read(authServisiProvider);
    try {
      await servis.kayitOl(
        ad: adController.text,
        soyad: soyadController.text,
        eposta: emailController.text,
        sifre: sifreController.text,
        dogumTarihi: DateTime(secilenYil!, ay!, secilenGun!),
      );
      if (!mounted) return;
      // Oturum açıldı; geri dönünce uygulama e-posta doğrulama
      // ekranını gösterir.
      Navigator.pop(context);
    } on AuthHatasi catch (e) {
      if (!mounted) return;
      setState(() => bekliyor = false);
      _hataGoster(e.mesaj);
      // Hesap açıldı ama sonraki adımda hata olduysa yine de geri dön.
      if (servis.kullanici != null) Navigator.pop(context);
    }
  }

  void _hataGoster(String mesaj) => mesajGoster(context, mesaj);

  Widget _kriterSatir(String metin, bool tamam) {
    return Row(
      children: [
        Text(
          tamam ? '✓' : '○',
          style: TextStyle(
            color: tamam ? context.renk.vurgu : context.renk.soluk,
            fontSize: 14,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          metin,
          style: TextStyle(
            color: tamam ? context.renk.vurgu : context.renk.soluk,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecor(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: context.renk.soluk, fontSize: 12),
      filled: true,
      fillColor: context.renk.arkaPlan,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: context.renk.cerceve),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: context.renk.cerceve),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: context.renk.vurgu),
      ),
    );
  }

  InputDecoration _dropdownDecor(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: context.renk.soluk, fontSize: 13),
      filled: true,
      fillColor: context.renk.arkaPlan,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: context.renk.cerceve),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: context.renk.cerceve),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: context.renk.vurgu),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool hepsiTamam = k1 && k2 && k3;

    return Scaffold(
      backgroundColor: context.renk.arkaPlan,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: context.renk.vurgu,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.person_add,
                        color: context.renk.vurguUstuYazi,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Hesap oluştur',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                        color: context.renk.baslik,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Portföyünü takip etmeye başla',
                      style: TextStyle(fontSize: 13, color: context.renk.soluk),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: adController,
                      style: TextStyle(color: context.renk.yazi),
                      decoration: _inputDecor('Ad'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: soyadController,
                      style: TextStyle(color: context.renk.yazi),
                      decoration: _inputDecor('Soyad'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              Text(
                'Doğum tarihi',
                style: TextStyle(fontSize: 12, color: context.renk.soluk),
              ),
              const SizedBox(height: 6),

              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      initialValue: secilenGun,
                      dropdownColor: context.renk.kart,
                      style: TextStyle(color: context.renk.yazi, fontSize: 13),
                      decoration: _dropdownDecor('Gün'),
                      isExpanded: true,
                      icon: Icon(
                        Icons.keyboard_arrow_down,
                        color: context.renk.soluk,
                        size: 18,
                      ),
                      items: List.generate(31, (i) => i + 1)
                          .map(
                            (g) =>
                                DropdownMenuItem(value: g, child: Text('$g')),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => secilenGun = v),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<String>(
                      initialValue: secilenAy,
                      dropdownColor: context.renk.kart,
                      style: TextStyle(color: context.renk.yazi, fontSize: 13),
                      decoration: _dropdownDecor('Ay'),
                      isExpanded: true,
                      icon: Icon(
                        Icons.keyboard_arrow_down,
                        color: context.renk.soluk,
                        size: 18,
                      ),
                      items: aylar
                          .map(
                            (a) => DropdownMenuItem(value: a, child: Text(a)),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => secilenAy = v),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<int>(
                      initialValue: secilenYil,
                      dropdownColor: context.renk.kart,
                      style: TextStyle(color: context.renk.yazi, fontSize: 13),
                      decoration: _dropdownDecor('Yıl'),
                      isExpanded: true,
                      icon: Icon(
                        Icons.keyboard_arrow_down,
                        color: context.renk.soluk,
                        size: 18,
                      ),
                      items: List.generate(60, (i) => 2010 - i)
                          .map(
                            (y) =>
                                DropdownMenuItem(value: y, child: Text('$y')),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => secilenYil = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                style: TextStyle(color: context.renk.yazi),
                decoration: _inputDecor('E-posta'),
              ),
              const SizedBox(height: 14),

              TextField(
                controller: sifreController,
                obscureText: !sifreGoster,
                onChanged: sifreKontrol,
                style: TextStyle(color: context.renk.yazi),
                decoration: _inputDecor('Şifre').copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(
                      sifreGoster ? Icons.visibility : Icons.visibility_off,
                      color: context.renk.soluk,
                      size: 20,
                    ),
                    onPressed: () => setState(() => sifreGoster = !sifreGoster),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              TextField(
                controller: sifreTekrarController,
                obscureText: !sifreTekrarGoster,
                style: TextStyle(color: context.renk.yazi),
                decoration: _inputDecor('Şifre tekrar').copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(
                      sifreTekrarGoster
                          ? Icons.visibility
                          : Icons.visibility_off,
                      color: context.renk.soluk,
                      size: 20,
                    ),
                    onPressed: () =>
                        setState(() => sifreTekrarGoster = !sifreTekrarGoster),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: context.renk.arkaPlan,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: context.renk.cerceve, width: 0.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _kriterSatir('En az 8 karakter', k1),
                    const SizedBox(height: 4),
                    _kriterSatir('En az 1 büyük harf', k2),
                    const SizedBox(height: 4),
                    _kriterSatir('En az 1 rakam', k3),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // İlk kayıtta zorunlu yasal uyarı.
              Container(
                decoration: kartSusu(context, yaricap: 10),
                child: CheckboxListTile(
                  value: uyariOnay,
                  onChanged: (v) => setState(() => uyariOnay = v ?? false),
                  activeColor: context.renk.vurgu,
                  checkColor: context.renk.vurguUstuYazi,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    TavsiyeNotu.metin,
                    style: TextStyle(fontSize: 12, color: context.renk.baslik),
                  ),
                  subtitle: Text(
                    'Okudum ve anladım.',
                    style: TextStyle(fontSize: 11, color: context.renk.soluk),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: hepsiTamam && uyariOnay && !bekliyor
                      ? kayitOl
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.renk.vurgu,
                    disabledBackgroundColor: context.renk.pasifButon,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Kayıt ol',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: hepsiTamam && uyariOnay
                          ? context.renk.vurguUstuYazi
                          : context.renk.cokSoluk,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Hesabın var mı?',
                      style: TextStyle(color: context.renk.soluk, fontSize: 13),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Giriş yap',
                        style: TextStyle(
                          color: context.renk.vurgu,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
