// submitAttempt sungguhan di emulator. Nyalakan emulatornya, lalu: npm run test:functions
import assert from 'node:assert/strict';
import { randomBytes } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { after, test } from 'node:test';
import { deleteApp, initializeApp } from 'firebase/app';
import { connectAuthEmulator, createUserWithEmailAndPassword, getAuth } from 'firebase/auth';
import {
  collection,
  connectFirestoreEmulator,
  doc,
  getDoc,
  getDocs,
  getFirestore,
} from 'firebase/firestore';
import { connectFunctionsEmulator, getFunctions, httpsCallable } from 'firebase/functions';

const questions = JSON.parse(
  readFileSync(new URL('../assets/content/questions.json', import.meta.url), 'utf8'),
);
const apps = [];
after(() => Promise.all(apps.map(deleteApp)));

async function client({ signIn = true } = {}) {
  const app = initializeApp({ projectId: 'demo-jawalingo', apiKey: 'demo' }, `app${apps.length}`);
  apps.push(app);
  const auth = getAuth(app);
  connectAuthEmulator(auth, 'http://127.0.0.1:9099', { disableWarnings: true });
  const db = getFirestore(app);
  connectFirestoreEmulator(db, '127.0.0.1', 8085);
  const functions = getFunctions(app, 'asia-southeast2');
  connectFunctionsEmulator(functions, '127.0.0.1', 5001);
  if (signIn) {
    const email = `fn-${randomBytes(6).toString('hex')}@example.com`;
    await createUserWithEmailAndPassword(auth, email, 'rahasia1');
  }
  const uid = auth.currentUser?.uid;
  return {
    submit: async (attempt) => (await httpsCallable(functions, 'submitAttempt')(attempt)).data,
    progress: async () => (await getDoc(doc(db, 'progress', uid))).data(),
    attempts: async () => (await getDocs(collection(db, `users/${uid}/attempts`))).docs,
  };
}

/** Percobaan dengan [correct] jawaban benar pertama; sisanya salah. */
function attempt(missionId, correct, finishedAt = Date.now(), changes = {}) {
  const answers = Object.fromEntries(
    questions
      .filter((q) => q.missionId === missionId)
      .map((q, i) => [
        q.questionId,
        i < correct ? q.correctId : q.options.find((o) => o.optionId !== q.correctId).optionId,
      ]),
  );
  return { attemptId: randomBytes(16).toString('hex'), missionId, version: 1, answers, finishedAt, ...changes };
}
const rejects = (promise, code, reason) =>
  assert.rejects(promise, (e) => {
    assert.equal(e.code, `functions/${code}`);
    assert.equal(e.details?.reason, reason);
    return true;
  });
const xpOf = (progress) => Object.keys(progress.correctAnswers).length * 10;

test('U06 XP 10, 20, 20; nilai terbaik dan kelulusan tidak turun', async () => {
  const user = await client();
  const results = [];
  for (const correct of [1, 2, 0]) results.push(await user.submit(attempt('M01', correct)));
  assert.deepEqual(results.map((r) => [r.score, r.xpDelta]), [[1, 10], [2, 10], [0, 0]]);
  const progress = await user.progress();
  assert.equal(xpOf(progress), 20);
  assert.equal(progress.missions.M01.bestScore, 2);
  assert.equal(progress.missions.M01.passed, true);
  assert.equal((await user.attempts()).length, 3);
});

test('U11 kiriman ulang, juga yang bersamaan, tercatat satu kali', async () => {
  const user = await client();
  const same = attempt('M01', 2);
  const results = await Promise.all(Array.from({ length: 5 }, () => user.submit(same)));
  results.push(await user.submit(same));
  for (const r of results) assert.deepEqual([r.score, r.xpDelta], [2, 20]);
  const progress = await user.progress();
  assert.equal(xpOf(progress), 20);
  assert.deepEqual(Object.values(progress.studyDays), [1]);
  assert.equal((await user.attempts()).length, 1);
});

test('ID sama dengan isi berbeda ditolak', async () => {
  const user = await client();
  const first = attempt('M01', 1);
  await user.submit(first);
  await rejects(
    user.submit({ ...attempt('M01', 3), attemptId: first.attemptId }),
    'already-exists',
    'conflict',
  );
  assert.equal(xpOf(await user.progress()), 10);
});

test('U09 tanggal belajar memakai waktu selesai dalam WIB', async () => {
  const user = await client();
  // Senin 23.30 WIB dan Selasa 00.10 WIB, sama-sama Senin dalam UTC.
  for (const time of ['2026-12-21T09:00:00Z', '2026-12-21T16:30:00Z', '2026-12-21T17:10:00Z']) {
    await user.submit(attempt('M01', 0, Date.parse(time)));
  }
  assert.deepEqual((await user.progress()).studyDays, { '2026-12-21': 2, '2026-12-22': 1 });
});

test('jam HP yang terlalu maju dibatasi ke waktu server', async () => {
  const user = await client();
  await user.submit(attempt('M01', 0, Date.now() + 30 * 86400000));
  const today = new Date(Date.now() + 7 * 3600000).toISOString().slice(0, 10);
  assert.deepEqual((await user.progress()).studyDays, { [today]: 1 });
});

test('U10 seluruh soal benar berhenti di 390 XP', async () => {
  const user = await client();
  for (let m = 1; m <= 13; m++) {
    await user.submit(attempt(`M${String(m).padStart(2, '0')}`, m === 13 ? 2 : 3));
  }
  assert.equal(xpOf(await user.progress()), 380);
  assert.equal((await user.submit(attempt('M13', 3))).xpDelta, 10);
  assert.equal((await user.submit(attempt('M13', 3))).xpDelta, 0);
  assert.equal(xpOf(await user.progress()), 390);
});

test('percobaan tidak sah ditolak tanpa mengubah progres', async () => {
  const user = await client();
  const good = attempt('M01', 3);
  const [first, ...rest] = Object.entries(good.answers);
  await rejects(user.submit(attempt('M02', 3)), 'failed-precondition', 'locked');
  await rejects(user.submit({ ...good, version: 99 }), 'failed-precondition', 'version');
  for (const bad of [
    null,
    { ...good, attemptId: '../x' },
    { ...good, missionId: 'M99' },
    { ...good, missionId: 'constructor' },
    { ...good, answers: Object.fromEntries(rest) },
    { ...good, answers: { ...good.answers, 'M02-Q01': 'A' } },
    { ...good, answers: { ...Object.fromEntries(rest), 'M02-Q01': 'A' } },
    { ...good, answers: { ...good.answers, [first[0]]: 'Z' } },
    { ...good, finishedAt: 'kemarin' },
  ]) {
    await rejects(user.submit(bad), 'invalid-argument', 'invalid');
  }
  // Skor kiriman klien diabaikan.
  assert.equal((await user.submit({ ...attempt('M01', 0), score: 3, xpDelta: 240 })).score, 0);
  assert.equal(xpOf(await user.progress()), 0);
});

test('tanpa sesi ditolak', async () => {
  const guest = await client({ signIn: false });
  await assert.rejects(guest.submit(attempt('M01', 3)), { code: 'functions/unauthenticated' });
});
