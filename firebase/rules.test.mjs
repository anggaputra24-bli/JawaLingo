// Butuh emulator yang sedang menyala. Jalankan: npm run test:rules
import { after, before, beforeEach, test } from 'node:test';
import { readFileSync } from 'node:fs';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  serverTimestamp,
  setDoc,
  updateDoc,
} from 'firebase/firestore';

let env;
const profile = (db, id) => doc(db, 'users', id);
const newProfile = (changes = {}) => ({
  displayName: 'Raka',
  onboardingDone: false,
  createdAt: serverTimestamp(),
  ...changes,
});

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-jawalingo-rules',
    firestore: {
      host: '127.0.0.1',
      port: 8085,
      rules: readFileSync(new URL('./firestore.rules', import.meta.url), 'utf8'),
    },
  });
});
beforeEach(() => env.clearFirestore());
after(() => env.cleanup());

const as = (id) => env.authenticatedContext(id).firestore();

test('pemilik bisa membuat, membaca, dan mengubah nama profilnya', async () => {
  const mine = profile(as('a'), 'a');
  await assertSucceeds(setDoc(mine, newProfile()));
  await assertSucceeds(getDoc(mine));
  await assertSucceeds(updateDoc(mine, { displayName: 'Sari', onboardingDone: true }));
});

test('akun lain dan tamu tidak bisa membaca atau menulis', async () => {
  await setDoc(profile(as('a'), 'a'), newProfile());
  for (const db of [as('b'), env.unauthenticatedContext().firestore()]) {
    await assertFails(getDoc(profile(db, 'a')));
    await assertFails(updateDoc(profile(db, 'a'), { displayName: 'Usil' }));
    await assertFails(setDoc(profile(db, 'c'), newProfile()));
    await assertFails(getDocs(collection(db, 'users')));
  }
});

test('profil tidak sah ditolak', async () => {
  const mine = profile(as('a'), 'a');
  for (const changes of [
    { displayName: 'R' },
    { displayName: 'x'.repeat(31) },
    { displayName: ' Raka ' },
    { onboardingDone: true },
    { createdAt: new Date(0) },
    { xp: 240 },
  ]) {
    await assertFails(setDoc(mine, newProfile(changes)));
  }
});

test('klien tidak bisa menulis XP, mengganti tanggal dibuat, atau menghapus profil', async () => {
  const mine = profile(as('a'), 'a');
  await setDoc(mine, newProfile());
  await assertFails(updateDoc(mine, { xp: 240 }));
  await assertFails(updateDoc(mine, { createdAt: serverTimestamp() }));
  await assertFails(deleteDoc(mine));
  await assertFails(setDoc(doc(as('a'), 'users/a/attempts/1'), { score: 3 }));
});

test('penanda penghapusan hanya milik server dan mengunci profil', async () => {
  const mine = profile(as('a'), 'a');
  await assertFails(setDoc(mine, newProfile({ deleting: true })));
  await setDoc(mine, newProfile());
  await assertFails(updateDoc(mine, { deleting: true }));
  await env.withSecurityRulesDisabled((context) =>
    setDoc(profile(context.firestore(), 'a'), { deleting: true }),
  );
  await assertSucceeds(getDoc(mine));
  await assertFails(updateDoc(mine, { displayName: 'Raka', onboardingDone: true }));
  await assertFails(setDoc(mine, newProfile()));
});

test('progres dan percobaan hanya bisa dibaca pemiliknya, tidak bisa ditulis siapa pun', async () => {
  await env.withSecurityRulesDisabled(async (context) => {
    await setDoc(doc(context.firestore(), 'progress/a'), { missions: {} });
    await setDoc(doc(context.firestore(), 'users/a/attempts/1'), { score: 2 });
  });
  await assertSucceeds(getDoc(doc(as('a'), 'progress/a')));
  await assertSucceeds(getDocs(collection(as('a'), 'users/a/attempts')));
  for (const db of [as('b'), env.unauthenticatedContext().firestore()]) {
    await assertFails(getDoc(doc(db, 'progress/a')));
    await assertFails(getDocs(collection(db, 'users/a/attempts')));
  }
  for (const path of ['progress/a', 'users/a/attempts/1', 'users/a/attempts/2']) {
    await assertFails(setDoc(doc(as('a'), path), { score: 3 }));
    await assertFails(deleteDoc(doc(as('a'), path)));
  }
});
