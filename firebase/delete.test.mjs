// deleteAccount sungguhan di emulator. Nyalakan emulatornya, lalu: npm run test:functions
import assert from 'node:assert/strict';
import { randomBytes } from 'node:crypto';
import { createRequire } from 'node:module';
import { readFileSync } from 'node:fs';
import { after, test } from 'node:test';
import { deleteApp, initializeApp } from 'firebase/app';
import {
  connectAuthEmulator,
  createUserWithEmailAndPassword,
  getAuth,
  signInWithEmailAndPassword,
} from 'firebase/auth';
import { connectFunctionsEmulator, getFunctions, httpsCallable } from 'firebase/functions';

// Akses admin hanya untuk memeriksa dan menyiapkan data di emulator.
process.env.FIRESTORE_EMULATOR_HOST = '127.0.0.1:8085';
process.env.FIREBASE_AUTH_EMULATOR_HOST = '127.0.0.1:9099';
const require = createRequire(new URL('../functions/package.json', import.meta.url));
const admin = require('firebase-admin/app').initializeApp({ projectId: 'demo-jawalingo' });
const db = require('firebase-admin/firestore').getFirestore(admin);
const identities = require('firebase-admin/auth').getAuth(admin);

const questions = JSON.parse(
  readFileSync(new URL('../assets/content/questions.json', import.meta.url), 'utf8'),
);
const apps = [];
after(() => Promise.all([...apps.map(deleteApp), require('firebase-admin/app').deleteApp(admin)]));

const password = 'rahasia1';
async function newUser() {
  const app = initializeApp({ projectId: 'demo-jawalingo', apiKey: 'demo' }, `del${apps.length}`);
  apps.push(app);
  const auth = getAuth(app);
  connectAuthEmulator(auth, 'http://127.0.0.1:9099', { disableWarnings: true });
  const functions = getFunctions(app, 'asia-southeast2');
  connectFunctionsEmulator(functions, '127.0.0.1', 5001);
  const email = `del-${randomBytes(6).toString('hex')}@example.com`;
  const { user } = await createUserWithEmailAndPassword(auth, email, password);
  await db.doc(`users/${user.uid}`).set({ displayName: 'Raka', onboardingDone: true });
  return {
    uid: user.uid,
    signIn: () => signInWithEmailAndPassword(auth, email, password),
    remove: () => httpsCallable(functions, 'deleteAccount')(),
    submit: () =>
      httpsCallable(
        functions,
        'submitAttempt',
      )({
        attemptId: randomBytes(16).toString('hex'),
        missionId: 'M01',
        version: 1,
        answers: Object.fromEntries(
          questions.filter((q) => q.missionId === 'M01').map((q) => [q.questionId, q.correctId]),
        ),
        finishedAt: Date.now(),
      }),
  };
}

const dataOf = async (uid) => {
  const [profile, progress, attempts] = await Promise.all([
    db.doc(`users/${uid}`).get(),
    db.doc(`progress/${uid}`).get(),
    db.collection(`users/${uid}/attempts`).get(),
  ]);
  return [profile.exists, progress.exists, attempts.size];
};
const hasIdentity = (uid) =>
  identities.getUser(uid).then(
    () => true,
    () => false,
  );

test('U03 menghapus data dan identitas B tanpa mengubah A', async () => {
  const [a, b] = [await newUser(), await newUser()];
  await Promise.all([a.submit(), b.submit()]);
  await b.remove();
  assert.deepEqual(await dataOf(b.uid), [false, false, 0]);
  assert.equal(await hasIdentity(b.uid), false);
  assert.deepEqual(await dataOf(a.uid), [true, true, 1]);
  assert.equal(await hasIdentity(a.uid), true);
});

test('penghapusan yang terhenti di tengah menolak kuis baru dan bisa dilanjutkan', async () => {
  const user = await newUser();
  await user.submit();
  // Keadaan setelah server berhenti sebelum data belajar habis terhapus.
  await db.doc(`users/${user.uid}`).set({ deleting: true });
  await assert.rejects(user.submit(), (e) => e.details?.reason === 'deleting');
  await user.signIn();
  await user.remove();
  assert.deepEqual(await dataOf(user.uid), [false, false, 0]);
  assert.equal(await hasIdentity(user.uid), false);
});

test('sesi lama harus memverifikasi ulang; datanya tidak tersentuh', async () => {
  const user = await newUser();
  // Emulator menerima token tanpa tanda tangan, jadi waktu masuknya bisa dimundurkan.
  const now = Math.floor(Date.now() / 1000);
  const encode = (value) => Buffer.from(JSON.stringify(value)).toString('base64url');
  const token = [
    encode({ alg: 'none', typ: 'JWT' }),
    encode({
      iss: 'https://securetoken.google.com/demo-jawalingo',
      aud: 'demo-jawalingo',
      sub: user.uid,
      user_id: user.uid,
      auth_time: now - 6 * 60,
      iat: now,
      exp: now + 3600,
    }),
    '',
  ].join('.');
  const response = await fetch(
    'http://127.0.0.1:5001/demo-jawalingo/asia-southeast2/deleteAccount',
    {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
      body: JSON.stringify({ data: null }),
    },
  );
  assert.equal((await response.json()).error.details.reason, 'reauth');
  assert.equal((await dataOf(user.uid))[0], true);
  assert.equal(await hasIdentity(user.uid), true);
});

test('tanpa sesi ditolak', async () => {
  const app = initializeApp({ projectId: 'demo-jawalingo', apiKey: 'demo' }, 'tamu');
  apps.push(app);
  const functions = getFunctions(app, 'asia-southeast2');
  connectFunctionsEmulator(functions, '127.0.0.1', 5001);
  await assert.rejects(httpsCallable(functions, 'deleteAccount')(), {
    code: 'functions/unauthenticated',
  });
});
