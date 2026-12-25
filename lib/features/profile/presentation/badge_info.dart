import 'dart:math';

import '../../quiz/domain/progress.dart';

/// Nama, gambar, dan syarat lencana. [progressOf] kosong jika syaratnya tidak perlu dihitung.
typedef BadgeInfo = ({
  LearningBadge badge,
  String name,
  String image,
  String requirement,
  String Function(Progress progress)? progressOf,
});

final List<BadgeInfo> badgeInfos = [
  (
    badge: LearningBadge.langkahPertama,
    name: 'Langkah Pertama',
    image: 'lencana_langkah_pertama',
    requirement: 'Lulus satu misi',
    progressOf: null,
  ),
  (
    badge: LearningBadge.rajinSinau,
    name: 'Rajin Sinau',
    image: 'lencana_rajin_sinau',
    requirement: 'Kumpulkan 30 XP',
    progressOf: (progress) => '${progress.xp}/30',
  ),
  (
    badge: LearningBadge.penjelajahJawa,
    name: 'Penjelajah Jawa',
    image: 'lencana_penjelajah_jawa',
    requirement: 'Lulus delapan misi',
    progressOf: (progress) => '${min(progress.passedCount, 8)}/8',
  ),
];
