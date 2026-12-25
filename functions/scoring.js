// Aturan penilaian tanpa Firebase, supaya mudah dibaca dan diuji. Padanannya di aplikasi:
// lib/features/quiz/domain/progress.dart
const PASSING_SCORE = 2;
const XP_PER_QUESTION = 10;

class Rejection extends Error {
  constructor(reason) {
    super(reason);
    this.reason = reason;
  }
}

const emptyProgress = () => ({ correctAnswers: {}, missions: {}, studyDays: {} });

/** Tanggal WIB (UTC+7), misalnya "2026-12-25". */
const dateWib = (millis) => new Date(millis + 7 * 3600 * 1000).toISOString().slice(0, 10);

/** Memeriksa bentuk kiriman dan mengembalikan hanya kolom yang dikenal. */
function parseAttempt(data, missions) {
  const { attemptId, missionId, version, answers, finishedAt } = data ?? {};
  const mission = missions.find((m) => m.missionId === missionId);
  const ids = Object.keys(mission?.questions ?? {});
  const valid =
    mission &&
    typeof attemptId === 'string' &&
    /^[0-9a-f]{32}$/.test(attemptId) &&
    Number.isInteger(version) &&
    Number.isInteger(finishedAt) &&
    finishedAt > 0 &&
    finishedAt < 8e15 &&
    answers !== null &&
    typeof answers === 'object' &&
    Object.keys(answers).length === ids.length &&
    ids.every((id) => mission.questions[id].options.includes(answers[id]));
  if (!valid) throw new Rejection('invalid');
  return { attemptId, missionId, version, answers, finishedAt };
}

/** Progres baru setelah satu percobaan. Melempar Rejection jika versi atau aksesnya tidak sesuai. */
function applyAttempt(progress, attempt, missions, now) {
  const mission = missions.find((m) => m.missionId === attempt.missionId);
  if (attempt.version !== mission.version) throw new Rejection('version');
  const previous = missions.find((m) => m.order === mission.order - 1);
  if (previous && !progress.missions[previous.missionId]?.passed) throw new Rejection('locked');

  const correct = Object.keys(mission.questions).filter(
    (id) => attempt.answers[id] === mission.questions[id].correctId,
  );
  const fresh = correct.filter((id) => !progress.correctAnswers[id]);
  const bestScore = Math.max(progress.missions[mission.missionId]?.bestScore ?? 0, correct.length);
  // Jam HP bisa terlalu maju; tanggal belajar tidak boleh melewati waktu server.
  const day = dateWib(Math.min(attempt.finishedAt, now));

  return {
    score: correct.length,
    xpDelta: fresh.length * XP_PER_QUESTION,
    progress: {
      correctAnswers: {
        ...progress.correctAnswers,
        ...Object.fromEntries(fresh.map((id) => [id, attempt.attemptId])),
      },
      missions: {
        ...progress.missions,
        [mission.missionId]: {
          bestScore,
          passed: bestScore >= PASSING_SCORE,
          lastAttemptId: attempt.attemptId,
        },
      },
      studyDays: { ...progress.studyDays, [day]: (progress.studyDays[day] ?? 0) + 1 },
    },
  };
}

module.exports = { Rejection, applyAttempt, emptyProgress, parseAttempt };
