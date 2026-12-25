import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'wib_date.dart';

/// Jam perangkat; diganti di tes.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Waktu sekarang untuk layar yang bergantung pada tanggal. Diperbarui saat tengah malam WIB dan
/// saat aplikasi dibuka kembali, supaya target harian kosong lagi pada hari baru.
final nowProvider = Provider<DateTime>((ref) {
  final now = ref.watch(clockProvider)();
  final midnightWib = wibDate(now).add(const Duration(hours: 24 - 7));
  final timer = Timer(midnightWib.difference(now), ref.invalidateSelf);
  final lifecycle = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref
    ..onDispose(timer.cancel)
    ..onDispose(lifecycle.dispose);
  return now;
});
