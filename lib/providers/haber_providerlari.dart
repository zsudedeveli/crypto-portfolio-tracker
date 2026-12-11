import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/duyuru.dart';
import '../services/haber_servisi.dart';

final haberServisiProvider = Provider<HaberServisi>((ref) => HaberServisi());

/// TCMB duyuruları. Sekmeler arasında gezerken tekrar indirilmesin diye
/// saklı tutulur; aşağı çekince yenilenir.
final duyurularProvider = FutureProvider<List<Duyuru>>((ref) {
  ref.keepAlive();
  return ref.watch(haberServisiProvider).duyurular();
});
