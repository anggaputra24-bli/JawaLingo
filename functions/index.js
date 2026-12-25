const { isDeepStrictEqual } = require('node:util');
const { initializeApp } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');
const { FieldValue, getFirestore } = require('firebase-admin/firestore');
const { HttpsError, onCall } = require('firebase-functions/v2/https');
const { Rejection, applyAttempt, emptyProgress, parseAttempt } = require('./scoring');
// Kunci jawaban tepercaya, dibuat dari assets/content oleh build-key.js.
const missions = require('./answer-key.json');

initializeApp();
const region = 'asia-southeast2';

const codes = {
  invalid: 'invalid-argument',
  conflict: 'already-exists',
  version: 'failed-precondition',
  locked: 'failed-precondition',
  deleting: 'failed-precondition',
};

/**
 * Menilai satu percobaan dan mencatatnya tepat satu kali. Kiriman ulang dengan ID dan isi yang sama
 * mengembalikan hasil pertama.
 */
exports.submitAttempt = onCall({ region, maxInstances: 5 }, async (request) => {
  const userId = request.auth?.uid;
  if (!userId) throw new HttpsError('unauthenticated', 'Masuk dulu.');
  try {
    const attempt = parseAttempt(request.data, missions);
    const db = getFirestore();
    const attemptRef = db.doc(`users/${userId}/attempts/${attempt.attemptId}`);
    const progressRef = db.doc(`progress/${userId}`);
    const profileRef = db.doc(`users/${userId}`);

    return await db.runTransaction(async (transaction) => {
      const [savedAttempt, savedProgress, profile] = await transaction.getAll(
        attemptRef,
        progressRef,
        profileRef,
      );
      if (profile.data()?.deleting) throw new Rejection('deleting');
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

const REAUTH_SECONDS = 5 * 60;

/**
 * Menghapus data belajar lalu identitas akun. Aman diulang: penanda `deleting` di profil bertahan
 * sampai akunnya terhapus, jadi proses yang gagal di tengah bisa dilanjutkan aplikasi.
 */
exports.deleteAccount = onCall({ region, maxInstances: 5 }, async (request) => {
  const userId = request.auth?.uid;
  if (!userId) throw new HttpsError('unauthenticated', 'Masuk dulu.');
  if (Date.now() / 1000 - request.auth.token.auth_time > REAUTH_SECONDS) {
    throw new HttpsError('failed-precondition', 'Verifikasi ulang dulu.', { reason: 'reauth' });
  }
  const db = getFirestore();
  const profile = db.doc(`users/${userId}`);
  // Menggantikan seluruh isi profil: nama langsung hilang dan percobaan baru ditolak.
  await profile.set({ deleting: true });
  await db.recursiveDelete(profile.collection('attempts'));
  await db.doc(`progress/${userId}`).delete();
  try {
    await getAuth().deleteUser(userId);
  } catch (error) {
    if (error.code !== 'auth/user-not-found') throw error;
  }
  await profile.delete();
});
