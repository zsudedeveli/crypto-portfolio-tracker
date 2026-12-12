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
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 14, color: context.renk.soluk),
          SizedBox(width: 6),
          Expanded(
            child: Text(
              metin,
              style: TextStyle(fontSize: 11, color: context.renk.soluk),
            ),
          ),
        ],
      ),
    );
  }
}

/// Yuvarlak köşeli, ince çerçeveli kart görünümü.
BoxDecoration kartSusu(BuildContext context, {double yaricap = 12}) =>
    BoxDecoration(
      color: context.renk.kart,
      borderRadius: BorderRadius.circular(yaricap),
      border: Border.all(color: context.renk.cerceve, width: 0.5),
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
      decoration: kartSusu(context),
      child: Column(
        children: [
          Icon(ikon, color: context.renk.soluk, size: 32),
          const SizedBox(height: 8),
          Text(
            mesaj,
            textAlign: TextAlign.center,
            style: TextStyle(color: context.renk.yazi, fontSize: 13),
          ),
          if (tekrarDene != null) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: tekrarDene,
              child: Text(
                'Tekrar dene',
                style: TextStyle(color: context.renk.vurgu),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Form alanları için ortak görünüm.
InputDecoration alanSusu(BuildContext context, String etiket, {String? ipucu}) {
  OutlineInputBorder cerceve(Color renk) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: renk),
  );
  return InputDecoration(
    labelText: etiket,
    hintText: ipucu,
    labelStyle: TextStyle(color: context.renk.soluk, fontSize: 12),
    hintStyle: TextStyle(color: context.renk.cokSoluk, fontSize: 12),
    filled: true,
    fillColor: context.renk.arkaPlan,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    border: cerceve(context.renk.cerceve),
    enabledBorder: cerceve(context.renk.cerceve),
    focusedBorder: cerceve(context.renk.vurgu),
    errorBorder: cerceve(context.renk.hata),
    focusedErrorBorder: cerceve(context.renk.hata),
  );
}

/// Ekranın altında kısa bir mesaj gösterir.
void mesajGoster(BuildContext context, String mesaj) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(mesaj)));
}
