import 'dart:ui';

import '../../../app/theme.dart';

/// Gambar dan warna kartu tiap bacaan.
({String image, Color color}) articleArt(String articleId) => switch (articleId) {
  'A02' => (image: 'wayang', color: AppColors.ungu),
  'A03' => (image: 'gong', color: AppColors.pucat),
  _ => (image: 'batik', color: AppColors.krem),
};
