import 'package:flutter/material.dart';

/// Uygulamanın bütün renkleri tek yerde.
/// Bir rengi değiştirmek istersen sadece burayı değiştirmen yeterli.
class Renk {
  Renk._(); // Bu sınıftan nesne oluşturulmasın, sadece sabitler var.

  static const arkaPlan = Color(0xFF064E3B); // koyu zümrüt yeşil
  static const kart = Color(0xFF065F46); // kart ve menü zemini
  static const cerceve = Color(0xFF047857); // ince kenarlıklar
  static const altin = Color(0xFFF5C518); // gold vurgu rengi
  static const altinUstuYazi = Color(0xFF1A1200); // gold buton üstündeki yazı
  static const baslik = Color(0xFFECFDF5); // en açık yazı (başlıklar)
  static const yazi = Color(0xFFA7F3D0); // form içi yazı
  static const soluk = Color(0xFF6EE7B7); // açık yeşil ikincil yazı
  static const cokSoluk = Color(0xFF4A7A6A); // pasif/ipucu yazısı
  static const pasifButon = Color(0xFF2D5A45); // tıklanamaz buton zemini
  static const acilirMenu = Color(0xFF065F46); // dropdown zemini
}
