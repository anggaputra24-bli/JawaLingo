const { isDeepStrictEqual } = require('node:util');
const { initializeApp } = require('firebase-admin/app');
const { FieldValue, getFirestore } = require('firebase-admin/firestore');
const { HttpsError, onCall } = require('firebase-functions/v2/https');
const { Rejection, applyAttempt, emptyProgress, parseAttempt } = require('./scoring');
// Kunci jawaban tepercaya, dibuat dari assets/content oleh build-key.js.
const missions = require('./answer-key.json');

initializeApp();

const codes = {
  invalid: 'invalid-argument',
  conflict: 'already-exists',
  version: 'failed-precondition',
  locked: 'failed-precondition',
};

/**
 * Menilai satu percobaan dan mencatatnya tepat satu kali. Kiriman ulang dengan ID dan isi yang sama
 * mengembalikan hasil pertama.
 */
exports.submitAttempt = onCall({ region: 'asia-southeast2', maxInstances: 5 }, async (request) => {
  const userId = request.auth?.uid;
  if (!userId) throw new HttpsError('unauthenticated', 'Masuk dulu.');
  try {
    const attempt = parseAttempt(request.data, missions);
    const db = getFirestore();
    const attemptRef = db.doc(`users/${userId}/attempts/${attempt.attemptId}`);
    const progressRef = db.doc(`progress/${userId}`);

    return await db.runTransaction(async (transaction) => {
      const [savedAttempt, savedProgress] = await transaction.getAll(attemptRef, progressRef);
      const progress = savedProgress.data() ?? emptyProgress();
      if (savedAttempt.exists) {
        const { score, xpDelta, createdAt, ...content } = savedAttempt.data();
        if (!isDeepStrictEqual(content, attempt)) throw new Rejection('conflict');
        return { score, xpDelta, progress };
      }
      const result = applyAttempt(progress, attempt, missions, Date.now());
      transaction.create(attemptRef, {
        ...attempt,
        score: result.score,
        xpDelta: result.xpDelta,
        createdAt: FieldValue.serverTimestamp(),
      });
      transaction.set(progressRef, result.progress);
      return result;
    });
  } catch (error) {
    if (!(error instanceof Rejection)) throw error;
    throw new HttpsError(codes[error.reason], 'Percobaan ditolak.', { reason: error.reason });
  }
});
