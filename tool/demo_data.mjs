// Membuat tiga akun demo di Firebase Emulator: npm run demo
// Kata sandinya ditanyakan (atau DEMO_PASSWORD) dan tidak pernah ditulis ke berkas atau layar.
// Menjalankan ulang mengembalikan ketiga akun ke kondisi awal; akun lain tidak disentuh.
import { randomBytes } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { createInterface } from 'node:readline';
import { Writable } from 'node:stream';
import { deleteApp, initializeApp } from 'firebase/app';
import {
  connectAuthEmulator,
  createUserWithEmailAndPassword,
  getAuth,
  signInWithEmailAndPassword,
} from 'firebase/auth';
import {
  connectFirestoreEmulator,
  doc,
  getDoc,
  getFirestore,
  serverTimestamp,
  setDoc,
  terminate,
  updateDoc,
} from 'firebase/firestore';
import { connectFunctionsEmulator, getFunctions, httpsCallable } from 'firebase/functions';

const project = 'demo-jawalingo';
const day = 24 * 3600 * 1000;
// Tiap percobaan: misi, jumlah benar, berapa hari lalu.
const accounts = [
  { email: 'baru@demo.test', name: 'Raka', attempts: [] },
  {
    email: 'm05@demo.test',
    name: 'Sari',
    attempts: [['M01', 1, 3], ['M01', 3, 3], ['M02', 3, 2], ['M03', 2, 2], ['M04', 3, 1]],
  },
  {
    email: 'lengkap@demo.test',
    name: 'Bima',
    attempts: [
      ['M01', 3, 4], ['M02', 2, 4], ['M03', 3, 3], ['M04', 3, 3], ['M05', 1, 2],
      ['M05', 3, 2], ['M06', 3, 2], ['M07', 3, 1], ['M08', 2, 1],
      ['M09', 3, 1], ['M10', 3, 1], ['M11', 2, 1], ['M12', 3, 1],
    ],
  },
];
const questions = JSON.parse(
  readFileSync(new URL('../assets/content/questions.json', import.meta.url), 'utf8'),
);

async function askPassword() {
  if (process.env.DEMO_PASSWORD) return process.env.DEMO_PASSWORD;
  const silent = new Writable({ write: (_chunk, _encoding, done) => done() });
  const input = createInterface({ input: process.stdin, output: silent, terminal: true });
  process.stdout.write('Kata sandi untuk akun demo (minimal 6 karakter): ');
  const answer = await new Promise((resolve) => input.question('', resolve));
  input.close();
  process.stdout.write('\n');
  return answer;
}

/** API admin yang hanya ada di emulator. */
async function admin(method, body) {
  const url = `http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/projects/${project}/accounts:${method}`;
  const response = await fetch(url, {
    method: 'POST',
    headers: { Authorization: 'Bearer owner', 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  });
  if (!response.ok) throw new Error(`Emulator menolak ${method}: ${await response.text()}`);
  return response.json();
}

function attempt([missionId, correct, daysAgo], minute) {
  const answers = questions
    .filter((q) => q.missionId === missionId)
    .map((q, i) => [
      q.questionId,
      i < correct ? q.correctId : q.options.find((o) => o.optionId !== q.correctId).optionId,
    ]);
  return {
    attemptId: randomBytes(16).toString('hex'),
    missionId,
    version: 1,
    answers: Object.fromEntries(answers),
    finishedAt: Date.now() - daysAgo * day + minute * 60000,
  };
}

const password = await askPassword();
if (password.length < 6) {
  console.error('Kata sandi minimal 6 karakter.');
  process.exit(1);
}

for (const { email, name, attempts } of accounts) {
  const app = initializeApp({ projectId: project, apiKey: 'demo' }, email);
  const auth = getAuth(app);
  connectAuthEmulator(auth, 'http://127.0.0.1:9099', { disableWarnings: true });
  const db = getFirestore(app);
  connectFirestoreEmulator(db, '127.0.0.1', 8085);
  const functions = getFunctions(app, 'asia-southeast2');
  connectFunctionsEmulator(functions, '127.0.0.1', 5001);

  const old = (await admin('lookup', { email: [email] })).users?.[0];
  if (old) {
    await admin('update', { localId: old.localId, password });
    await signInWithEmailAndPassword(auth, email, password);
    await httpsCallable(functions, 'deleteAccount')();
  }
  const { user } = await createUserWithEmailAndPassword(auth, email, password);
  const profile = doc(db, 'users', user.uid);
  await setDoc(profile, { displayName: name, onboardingDone: false, createdAt: serverTimestamp() });
  await updateDoc(profile, { onboardingDone: true });
  // Lewat submitAttempt yang sama dengan aplikasi, supaya progresnya selalu sah.
  for (const [i, item] of attempts.entries()) {
    await httpsCallable(functions, 'submitAttempt')(attempt(item, i));
  }
  const progress = (await getDoc(doc(db, 'progress', user.uid))).data();
  const passed = Object.values(progress?.missions ?? {}).filter((m) => m.passed).length;
  const xp = Object.keys(progress?.correctAnswers ?? {}).length * 10;
  console.log(`${email}  ${name}: ${passed} misi lulus, ${xp} XP`);
  await terminate(db);
  await deleteApp(app);
}
