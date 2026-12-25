import 'package:flutter_test/flutter_test.dart';
import 'package:jawalingo/core/content/review_status.dart';
import 'package:jawalingo/core/wib_date.dart';
import 'package:jawalingo/features/learn/domain/mission.dart';
import 'package:jawalingo/features/learn/domain/question.dart';
import 'package:jawalingo/features/quiz/domain/progress.dart';

final missions = [
  for (var i = 1; i <= 13; i++)
    Mission(
      missionId: 'M${'$i'.padLeft(2, '0')}',
      order: i,
      category: '',
      title: '',
      objective: '',
      body: '',
      examples: const [],
      version: 1,
      reviewStatus: ReviewStatus.draft,
    ),
];

/// Tiga soal misi; kuncinya selalu A.
List<Question> questionsOf(String missionId) => [
  for (var i = 1; i <= 3; i++)
    Question(
      questionId: '$missionId-Q0$i',
      missionId: missionId,
      instruction: '',
      prompt: '',
      options: const [
        QuestionOption(optionId: 'A', text: 'a'),
        QuestionOption(optionId: 'B', text: 'b'),
        QuestionOption(optionId: 'C', text: 'c'),
      ],
      correctId: 'A',
      explanations: const {},
      reviewStatus: ReviewStatus.draft,
    ),
];

// 21 Desember 2026 adalah hari Senin; pukul 05.00 UTC = 12.00 WIB.
final senin = DateTime.utc(2026, 12, 21, 5);
final selasa = senin.add(const Duration(days: 1));
final rabu = senin.add(const Duration(days: 2));
final kamis = senin.add(const Duration(days: 3));

AttemptResult attempt(Progress progress, String missionId, Set<int> correct, [DateTime? at]) =>
    progress.applyAttempt(
      missionId: missionId,
      questions: questionsOf(missionId),
      answers: {for (var i = 1; i <= 3; i++) '$missionId-Q0$i': correct.contains(i) ? 'A' : 'B'},
      finishedAt: at ?? senin,
    );

Progress completeAll(Set<int> Function(String missionId) correct) => missions.fold(
  const Progress(),
  (p, m) => attempt(p, m.missionId, correct(m.missionId)).progress,
);

void main() {
  test('contoh perhitungan PRD halaman 10', () {
    final satu = attempt(const Progress(), 'M01', {1}, senin);
    expect(satu.xpDelta, 10);
    expect(satu.progress.xp, 10);
    expect(satu.progress.isPassed('M01'), isFalse);

    final dua = attempt(satu.progress, 'M01', {1, 2}, senin);
    expect(dua.xpDelta, 10);
    expect(dua.progress.xp, 20);
    expect(dua.progress.statusOf(missions[1], missions), MissionStatus.available);

    final tiga = attempt(dua.progress, 'M01', {1, 2, 3}, selasa);
    expect(tiga.xpDelta, 10);
    expect(tiga.progress.xp, 30);
    expect(tiga.progress.streakAt(selasa), 2);

    final empat = attempt(tiga.progress, 'M01', {1}, selasa);
    expect(empat.xpDelta, 0);
    expect(empat.score, 1);
    expect(empat.progress.bestScores['M01'], 3);
    expect(empat.progress.isPassed('M01'), isTrue);
  });

  group('R01 kelulusan', () {
    test('lulus jika benar minimal 2', () {
      for (final (correct, passed) in [
        (<int>{}, false),
        ({1}, false),
        ({1, 3}, true),
        ({1, 2, 3}, true),
      ]) {
        final result = attempt(const Progress(), 'M01', correct);
        expect(result.score, correct.length);
        expect(result.progress.isPassed('M01'), passed);
      }
    });

    test('percobaan tidak lengkap atau tidak sah ditolak', () {
      Progress apply(Map<String, String> answers) => const Progress()
          .applyAttempt(
            missionId: 'M01',
            questions: questionsOf('M01'),
            answers: answers,
            finishedAt: senin,
          )
          .progress;
      expect(() => apply({'M01-Q01': 'A', 'M01-Q02': 'A'}), throwsArgumentError);
      expect(() => apply({'M01-Q01': 'A', 'M01-Q02': 'A', 'M02-Q01': 'A'}), throwsArgumentError);
      expect(() => apply({'M01-Q01': 'A', 'M01-Q02': 'A', 'M01-Q03': 'Z'}), throwsArgumentError);
    });
  });

  test('R02 misi terbuka berurutan dan kelulusan permanen', () {
    var p = const Progress();
    expect(p.statusOf(missions[0], missions), MissionStatus.available);
    expect(p.statusOf(missions[1], missions), MissionStatus.locked);

    p = attempt(p, 'M01', {1}).progress;
    expect(p.statusOf(missions[0], missions), MissionStatus.needsPractice);
    expect(p.statusOf(missions[1], missions), MissionStatus.locked);

    p = attempt(p, 'M01', {1, 2}).progress;
    p = attempt(p, 'M01', {}).progress;
    expect(p.statusOf(missions[0], missions), MissionStatus.passed);
    expect(p.statusOf(missions[1], missions), MissionStatus.available);
    expect(p.statusOf(missions[2], missions), MissionStatus.locked);
  });

  group('R03 XP', () {
    test('uji U06: XP kumulatif 10, 20, 20', () {
      var p = attempt(const Progress(), 'M01', {1}).progress;
      expect(p.xp, 10);
      p = attempt(p, 'M01', {1, 2}).progress;
      expect(p.xp, 20);
      p = attempt(p, 'M01', {}).progress;
      expect(p.xp, 20);
      expect(p.bestScores['M01'], 2);
    });

    test('uji U10: berhenti di 390 XP, level 8, tiga lencana', () {
      var p = completeAll((id) => id == 'M13' ? {1, 2} : {1, 2, 3});
      expect(p.xp, 380);
      p = attempt(p, 'M13', {1, 2, 3}).progress;
      final ulang = attempt(p, 'M13', {1, 2, 3}, selasa);
      expect(ulang.xpDelta, 0);
      expect(ulang.progress.xp, 390);
      expect(ulang.progress.level, 8);
      expect(ulang.progress.badges, LearningBadge.values.toSet());
      expect(ulang.progress.reachedTargetAt(selasa), isTrue);
    });
  });

  test('R04 batas level', () {
    for (final (xp, level) in [
      (0, 1),
      (40, 1),
      (50, 2),
      (100, 3),
      (150, 4),
      (200, 5),
      (240, 5),
      (390, 8),
    ]) {
      final p = Progress(correctQuestionIds: {for (var i = 0; i < xp ~/ 10; i++) '$i'});
      expect(p.level, level, reason: '$xp XP');
    }
  });

  group('R05 target harian', () {
    test('kuis dengan skor 0 tetap mencapai target', () {
      final p = attempt(const Progress(), 'M01', {}, senin).progress;
      expect(p.reachedTargetAt(senin), isTrue);
      expect(p.reachedTargetAt(selasa), isFalse);
    });

    test('hari berganti pukul 00.00 WIB, yaitu 17.00 UTC', () {
      final sebelum = DateTime.utc(2026, 12, 21, 16, 59, 59);
      final sesudah = DateTime.utc(2026, 12, 21, 17);
      expect(wibDate(sebelum), DateTime.utc(2026, 12, 21));
      expect(wibDate(sesudah), DateTime.utc(2026, 12, 22));
      // Zona waktu perangkat tidak berpengaruh.
      expect(wibDate(sesudah.toLocal()), DateTime.utc(2026, 12, 22));
    });
  });

  group('R06 hari beruntun', () {
    test('uji U09: 1, 1, 2, lalu 0, dan mulai lagi dari 1', () {
      var p = attempt(const Progress(), 'M01', {1}, senin).progress;
      expect(p.streakAt(senin), 1);
      p = attempt(p, 'M01', {1}, senin).progress;
      expect(p.streakAt(senin), 1);
      p = attempt(p, 'M01', {1}, selasa).progress;
      expect(p.streakAt(selasa), 2);
      expect(p.streakAt(rabu), 2, reason: 'masih dihitung sampai akhir hari berikutnya');
      expect(p.streakAt(kamis), 0);
      p = attempt(p, 'M01', {1}, kamis).progress;
      expect(p.streakAt(kamis), 1);
    });

    test('akun baru 0, dan pergantian tahun tetap berurutan', () {
      expect(const Progress().streakAt(senin), 0);
      final p = Progress(
        studyDates: {DateTime.utc(2026, 12, 30), DateTime.utc(2026, 12, 31), DateTime.utc(2027)},
      );
      expect(p.streakAt(DateTime.utc(2027, 1, 1, 5)), 3);
    });
  });

  test('R07 lencana sesuai syarat dan tidak hilang', () {
    var p = attempt(const Progress(), 'M01', {1}).progress;
    expect(p.badges, isEmpty);
    p = attempt(p, 'M01', {1, 2}).progress;
    expect(p.badges, {LearningBadge.langkahPertama});
    p = attempt(p, 'M01', {3}).progress;
    expect(p.badges, {LearningBadge.langkahPertama, LearningBadge.rajinSinau});
    p = attempt(p, 'M01', {}).progress;
    expect(p.badges, {LearningBadge.langkahPertama, LearningBadge.rajinSinau});
  });

  group('rekomendasi Beranda', () {
    test('misi terbuka pertama yang belum lulus', () {
      expect(const Progress().recommend(missions), missions[0]);
      final gagal = attempt(const Progress(), 'M01', {1}).progress;
      expect(gagal.recommend(missions), missions[0]);
      final lulus = attempt(const Progress(), 'M01', {1, 2}).progress;
      expect(lulus.recommend(missions), missions[1]);
    });

    test('semua lulus: nilai terendah, seri memilih nomor terkecil', () {
      final p = completeAll((id) => id == 'M04' || id == 'M06' ? {1, 2} : {1, 2, 3});
      expect(p.recommend(missions), missions[3]);
    });

    test('semua sempurna: kosong, Beranda menampilkan "Pilih latihan"', () {
      expect(completeAll((_) => {1, 2, 3}).recommend(missions), isNull);
    });
  });
}
