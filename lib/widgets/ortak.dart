// Birden çok ekranda kullanılan küçük parçalar (widget'lar).
import 'package:flutter/material.dart';

import '../theme/app_renkleri.dart';

/// Her ana ekranda görünen yasal uyarı.
class TavsiyeNotu extends StatelessWidget {
  const TavsiyeNotu({super.key});

  /// Uyarı metni tek yerde dursun; kayıt ekranı da bunu kullanacak.
  static const metin =
      'Bu uygulama yatırım tavsiyesi vermez; veriler bilgi amaçlıdır.';

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 14, color: Renk.soluk),
          SizedBox(width: 6),
          Expanded(
            child: Text(
              metin,
              style: TextStyle(fontSize: 11, color: Renk.soluk),
            ),
          ),
        ],
      ),
    );
  }
}

/// Yuvarlak köşeli, ince çerçeveli kart görünümü.
BoxDecoration kartSusu({double yaricap = 12}) => BoxDecoration(
  color: Renk.kart,
  borderRadius: BorderRadius.circular(yaricap),
  border: Border.all(color: Renk.cerceve, width: 0.5),
);

/// Bir şey ters gidince gösterilen kutu ("Tekrar dene" butonuyla).
class HataKutusu extends StatelessWidget {
  const HataKutusu({
    super.key,
    required this.mesaj,
    this.tekrarDene,
    this.ikon = Icons.error_outline,
  });

  final String mesaj;
  final VoidCallback? tekrarDene;
  final IconData ikon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: kartSusu(),
      child: Column(
        children: [
          Icon(ikon, color: Renk.soluk, size: 32),
          const SizedBox(height: 8),
          Text(
            mesaj,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Renk.yazi, fontSize: 13),
          ),
          if (tekrarDene != null) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: tekrarDene,
              child: const Text(
                'Tekrar dene',
                style: TextStyle(color: Renk.altin),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Form alanları için ortak görünüm.
InputDecoration alanSusu(String etiket, {String? ipucu}) {
  OutlineInputBorder cerceve(Color renk) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: renk),
  );
  return InputDecoration(
    labelText: etiket,
    hintText: ipucu,
    labelStyle: const TextStyle(color: Renk.soluk, fontSize: 12),
    hintStyle: const TextStyle(color: Renk.cokSoluk, fontSize: 12),
    filled: true,
    fillColor: Renk.arkaPlan,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    border: cerceve(Renk.cerceve),
    enabledBorder: cerceve(Renk.cerceve),
    focusedBorder: cerceve(Renk.altin),
    errorBorder: cerceve(Colors.redAccent),
    focusedErrorBorder: cerceve(Colors.redAccent),
  );
}

/// Ekranın altında kısa bir mesaj gösterir.
void mesajGoster(BuildContext context, String mesaj) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(mesaj)));
}
