import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class KayitEkrani extends StatefulWidget {
  const KayitEkrani({super.key});

  @override
  State<KayitEkrani> createState() => _KayitEkraniState();
}

class _KayitEkraniState extends State<KayitEkrani> {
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
    setState(() {
      k1 = v.length >= 8;
      k2 = v.contains(RegExp(r'[A-Z]'));
      k3 = v.contains(RegExp(r'[0-9]'));
    });
  }

  Future<void> kayitOl() async {
    if (adController.text.isEmpty || soyadController.text.isEmpty) {
      _hataGoster('Ad ve soyad boş bırakılamaz!');
      return;
    }
    if (!k1 || !k2 || !k3) {
      _hataGoster('Şifre kriterlerini sağlamıyor!');
      return;
    }
    if (sifreController.text != sifreTekrarController.text) {
      _hataGoster('Şifreler eşleşmiyor!');
      return;
    }
    if (secilenGun == null || secilenAy == null || secilenYil == null) {
      _hataGoster('Doğum tarihi seçiniz!');
      return;
    }
    try {
      final sonuc = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text,
        password: sifreController.text,
      );
      await sonuc.user?.updateDisplayName(adController.text);
      await FirebaseAuth.instance.signOut();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Hesabın oluşturuldu! Giriş yapabilirsin.'),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      _hataGoster('Hata: $e');
    }
  }

  void _hataGoster(String mesaj) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mesaj)));
  }

  Widget _kriterSatir(String metin, bool tamam) {
    return Row(
      children: [
        Text(
          tamam ? '✓' : '○',
          style: TextStyle(
            color: tamam ? const Color(0xFFF5C518) : const Color(0xFF6EE7B7),
            fontSize: 14,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          metin,
          style: TextStyle(
            color: tamam ? const Color(0xFFF5C518) : const Color(0xFF6EE7B7),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecor(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Color(0xFF6EE7B7), fontSize: 12),
      filled: true,
      fillColor: const Color(0xFF064E3B),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF047857)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF047857)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFF5C518)),
      ),
    );
  }

  InputDecoration _dropdownDecor(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF6EE7B7), fontSize: 13),
      filled: true,
      fillColor: const Color(0xFF064E3B),
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF047857)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF047857)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFF5C518)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool hepsiTamam = k1 && k2 && k3;

    return Scaffold(
      backgroundColor: const Color(0xFF064E3B),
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
                        color: const Color(0xFFF5C518),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.person_add,
                        color: Color(0xFF1A1200),
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Hesap oluştur',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFFECFDF5),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Yatırım yolculuğuna başla',
                      style: TextStyle(fontSize: 13, color: Color(0xFF6EE7B7)),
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
                      style: const TextStyle(color: Color(0xFFA7F3D0)),
                      decoration: _inputDecor('Ad'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: soyadController,
                      style: const TextStyle(color: Color(0xFFA7F3D0)),
                      decoration: _inputDecor('Soyad'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              const Text(
                'Doğum tarihi',
                style: TextStyle(fontSize: 12, color: Color(0xFF6EE7B7)),
              ),
              const SizedBox(height: 6),

              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: secilenGun,
                      dropdownColor: const Color(0xFF065F46),
                      style: const TextStyle(
                        color: Color(0xFFA7F3D0),
                        fontSize: 13,
                      ),
                      decoration: _dropdownDecor('Gün'),
                      isExpanded: true,
                      icon: const Icon(
                        Icons.keyboard_arrow_down,
                        color: Color(0xFF6EE7B7),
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
                      value: secilenAy,
                      dropdownColor: const Color(0xFF065F46),
                      style: const TextStyle(
                        color: Color(0xFFA7F3D0),
                        fontSize: 13,
                      ),
                      decoration: _dropdownDecor('Ay'),
                      isExpanded: true,
                      icon: const Icon(
                        Icons.keyboard_arrow_down,
                        color: Color(0xFF6EE7B7),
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
                      value: secilenYil,
                      dropdownColor: const Color(0xFF065F46),
                      style: const TextStyle(
                        color: Color(0xFFA7F3D0),
                        fontSize: 13,
                      ),
                      decoration: _dropdownDecor('Yıl'),
                      isExpanded: true,
                      icon: const Icon(
                        Icons.keyboard_arrow_down,
                        color: Color(0xFF6EE7B7),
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
                style: const TextStyle(color: Color(0xFFA7F3D0)),
                decoration: _inputDecor('E-posta'),
              ),
              const SizedBox(height: 14),

              TextField(
                controller: sifreController,
                obscureText: !sifreGoster,
                onChanged: sifreKontrol,
                style: const TextStyle(color: Color(0xFFA7F3D0)),
                decoration: _inputDecor('Şifre').copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(
                      sifreGoster ? Icons.visibility : Icons.visibility_off,
                      color: const Color(0xFF6EE7B7),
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
                style: const TextStyle(color: Color(0xFFA7F3D0)),
                decoration: _inputDecor('Şifre tekrar').copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(
                      sifreTekrarGoster
                          ? Icons.visibility
                          : Icons.visibility_off,
                      color: const Color(0xFF6EE7B7),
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
                  color: const Color(0xFF064E3B),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: const Color(0xFF047857),
                    width: 0.5,
                  ),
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
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: hepsiTamam ? kayitOl : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: hepsiTamam
                        ? const Color(0xFFF5C518)
                        : const Color(0xFF2D5A45),
                    disabledBackgroundColor: const Color(0xFF2D5A45),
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
                      color: hepsiTamam
                          ? const Color(0xFF1A1200)
                          : const Color(0xFF4A7A6A),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Hesabın var mı?',
                      style: TextStyle(color: Color(0xFF6EE7B7), fontSize: 13),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Giriş yap',
                        style: TextStyle(
                          color: Color(0xFFF5C518),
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
