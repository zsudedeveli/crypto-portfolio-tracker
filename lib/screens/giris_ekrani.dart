// Giriş ekranı: e-posta + şifre ile giriş ve "şifremi unuttum".
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/portfoy_providerlari.dart';
import '../services/auth_servisi.dart';
import '../theme/app_renkleri.dart';
import '../utils/auth_hatalari.dart';
import '../widgets/ortak.dart';
import 'kayit_ekrani.dart';

class GirisEkrani extends ConsumerStatefulWidget {
  const GirisEkrani({super.key});

  @override
  ConsumerState<GirisEkrani> createState() => _GirisEkraniState();
}

class _GirisEkraniState extends ConsumerState<GirisEkrani> {
  final _formAnahtari = GlobalKey<FormState>();
  final _eposta = TextEditingController();
  final _sifre = TextEditingController();
  bool _sifreGoster = false;
  bool _bekliyor = false;

  @override
  void dispose() {
    _eposta.dispose();
    _sifre.dispose();
    super.dispose();
  }

  Future<void> _girisYap() async {
    if (!_formAnahtari.currentState!.validate()) return;
    setState(() => _bekliyor = true);
    try {
      await ref.read(authServisiProvider).girisYap(_eposta.text, _sifre.text);
      // Başarılı olunca uygulama kendiliğinden ana ekrana geçer.
    } on AuthHatasi catch (e) {
      if (mounted) mesajGoster(context, e.mesaj);
    } finally {
      if (mounted) setState(() => _bekliyor = false);
    }
  }

  Future<void> _sifremiUnuttum() async {
    final kutu = TextEditingController(text: _eposta.text);
    final eposta = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: Renk.kart,
        title: const Text(
          'Şifreni sıfırla',
          style: TextStyle(color: Renk.baslik),
        ),
        content: TextField(
          controller: kutu,
          keyboardType: TextInputType.emailAddress,
          style: const TextStyle(color: Renk.yazi),
          decoration: alanSusu('E-posta'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Vazgeç', style: TextStyle(color: Renk.soluk)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, kutu.text),
            child: const Text('Gönder', style: TextStyle(color: Renk.altin)),
          ),
        ],
      ),
    );
    kutu.dispose();
    if (eposta == null || !mounted) return;
    final hata = epostaDogrula(eposta);
    if (hata != null) {
      mesajGoster(context, hata);
      return;
    }
    try {
      await ref.read(authServisiProvider).sifreSifirla(eposta);
      if (mounted) {
        mesajGoster(
          context,
          'Bu e-postayla bir hesap varsa sıfırlama bağlantısı gönderildi.',
        );
      }
    } on AuthHatasi catch (e) {
      if (mounted) mesajGoster(context, e.mesaj);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Renk.arkaPlan,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formAnahtari,
              child: Column(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Renk.altin,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.trending_up,
                      color: Renk.altinUstuYazi,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Hoş geldin',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                      color: Renk.baslik,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Portföyüne devam et',
                    style: TextStyle(fontSize: 14, color: Renk.soluk),
                  ),
                  const SizedBox(height: 40),
                  TextFormField(
                    controller: _eposta,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    style: const TextStyle(color: Renk.yazi),
                    decoration: alanSusu('E-posta'),
                    validator: epostaDogrula,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _sifre,
                    obscureText: !_sifreGoster,
                    autofillHints: const [AutofillHints.password],
                    style: const TextStyle(color: Renk.yazi),
                    decoration: alanSusu('Şifre').copyWith(
                      suffixIcon: IconButton(
                        icon: Icon(
                          _sifreGoster
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: Renk.soluk,
                          size: 20,
                        ),
                        onPressed: () =>
                            setState(() => _sifreGoster = !_sifreGoster),
                      ),
                    ),
                    validator: (s) =>
                        (s == null || s.isEmpty) ? 'Şifre boş olamaz' : null,
                    onFieldSubmitted: (_) => _girisYap(),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _sifremiUnuttum,
                      child: const Text(
                        'Şifremi unuttum',
                        style: TextStyle(color: Renk.soluk, fontSize: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _bekliyor ? null : _girisYap,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Renk.altin,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _bekliyor
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Renk.altinUstuYazi,
                              ),
                            )
                          : const Text(
                              'Giriş yap',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Renk.altinUstuYazi,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Hesabın yok mu?',
                        style: TextStyle(color: Renk.soluk, fontSize: 13),
                      ),
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const KayitEkrani(),
                          ),
                        ),
                        child: const Text(
                          'Kayıt ol',
                          style: TextStyle(
                            color: Renk.altin,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const TavsiyeNotu(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
