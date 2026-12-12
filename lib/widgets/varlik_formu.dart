// Varlık ekleme ve düzenleme formu (alttan açılan pencere).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/varlik.dart';
import '../providers/portfoy_providerlari.dart';
import '../services/portfoy_servisi.dart';
import '../theme/app_renkleri.dart';
import '../utils/bicim.dart';
import '../utils/dogrulama.dart';
import 'ortak.dart';

/// Formu açar. [mevcut] verilirse düzenleme, verilmezse ekleme yapar.
Future<void> varlikFormuAc(BuildContext context, {Varlik? mevcut}) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: context.renk.kart,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => VarlikFormu(mevcut: mevcut),
  );
}

class VarlikFormu extends ConsumerStatefulWidget {
  const VarlikFormu({super.key, this.mevcut});

  final Varlik? mevcut;

  @override
  ConsumerState<VarlikFormu> createState() => _VarlikFormuState();
}

class _VarlikFormuState extends ConsumerState<VarlikFormu> {
  final _formAnahtari = GlobalKey<FormState>();
  late final TextEditingController _sembol;
  late final TextEditingController _adet;
  late final TextEditingController _fiyat;
  late VarlikTuru _tur;
  late DateTime _tarih;
  bool _kaydediliyor = false;

  bool get _duzenleme => widget.mevcut != null;

  @override
  void initState() {
    super.initState();
    final m = widget.mevcut;
    _sembol = TextEditingController(text: m?.sembol ?? '');
    _adet = TextEditingController(text: m == null ? '' : adetYazi(m.adet));
    _fiyat = TextEditingController(
      text: m == null ? '' : m.alisFiyati.toString().replaceAll('.', ','),
    );
    _tur = m?.tur ?? VarlikTuru.kripto;
    _tarih = m?.islemTarihi ?? DateTime.now();
  }

  @override
  void dispose() {
    _sembol.dispose();
    _adet.dispose();
    _fiyat.dispose();
    super.dispose();
  }

  Future<void> _tarihSec() async {
    final secilen = await showDatePicker(
      context: context,
      initialDate: _tarih,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      helpText: 'İşlem tarihi',
      cancelText: 'Vazgeç',
      confirmText: 'Seç',
    );
    if (secilen != null) setState(() => _tarih = secilen);
  }

  Future<void> _kaydet() async {
    if (!_formAnahtari.currentState!.validate()) return;
    final servis = ref.read(portfoyServisiProvider);
    if (servis == null) {
      mesajGoster(context, PortfoyServisi.desteklenmiyorMesaji);
      return;
    }

    final varlik = Varlik(
      id: widget.mevcut?.id ?? '',
      sembol: _sembol.text.trim().toUpperCase(),
      tur: _tur,
      adet: kullaniciSayisi(_adet.text)!,
      alisFiyati: kullaniciSayisi(_fiyat.text)!,
      islemTarihi: _tarih,
    );

    setState(() => _kaydediliyor = true);
    try {
      if (_duzenleme) {
        await servis.varlikGuncelle(varlik);
      } else {
        await servis.varlikEkle(varlik);
      }
      if (!mounted) return;
      Navigator.pop(context);
      mesajGoster(
        context,
        _duzenleme
            ? '${varlik.sembol} güncellendi'
            : '${varlik.sembol} eklendi',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _kaydediliyor = false);
      mesajGoster(context, PortfoyServisi.hataMesaji(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        // Klavye açılınca form yukarı kaysın.
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formAnahtari,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _duzenleme ? 'Varlığı düzenle' : 'Varlık ekle',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: context.renk.baslik,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in VarlikTuru.values)
                    ChoiceChip(
                      label: Text(t.etiket),
                      selected: _tur == t,
                      onSelected: _duzenleme
                          ? null // Türü değiştirmek yerine sil ve yeniden ekle.
                          : (_) => setState(() => _tur = t),
                      selectedColor: context.renk.vurgu,
                      backgroundColor: context.renk.arkaPlan,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        color: _tur == t
                            ? context.renk.vurguUstuYazi
                            : context.renk.yazi,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _sembol,
                enabled: !_duzenleme,
                textCapitalization: TextCapitalization.characters,
                style: TextStyle(color: context.renk.yazi),
                decoration: alanSusu(context, 'Sembol', ipucu: _tur.ornek),
                validator: sembolDogrula,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _adet,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: TextStyle(color: context.renk.yazi),
                decoration: alanSusu(context, 'Adet'),
                validator: (d) => pozitifSayiDogrula(d, alan: 'Adet'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _fiyat,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: TextStyle(color: context.renk.yazi),
                decoration: alanSusu(context, 'Birim alış fiyatı (₺)'),
                validator: (d) => pozitifSayiDogrula(d, alan: 'Alış fiyatı'),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _tarihSec,
                borderRadius: BorderRadius.circular(10),
                child: InputDecorator(
                  decoration: alanSusu(context, 'İşlem tarihi'),
                  child: Text(
                    tarihYazi(_tarih),
                    style: TextStyle(color: context.renk.yazi),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _kaydediliyor ? null : _kaydet,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.renk.vurgu,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _kaydediliyor
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: context.renk.vurguUstuYazi,
                          ),
                        )
                      : Text(
                          _duzenleme ? 'Kaydet' : 'Ekle',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: context.renk.vurguUstuYazi,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
