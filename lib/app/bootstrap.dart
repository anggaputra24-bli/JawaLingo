import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

// Alamat laptop yang menjalankan emulator. Di web sama dengan alamat halamannya; di emulator Android
// `localhost` otomatis diarahkan ke laptop; di HP fisik isi --dart-define=EMULATOR_HOST=<IP laptop>.
const _hostOverride = String.fromEnvironment('EMULATOR_HOST');

/// Menyambungkan aplikasi ke Firebase Emulator.
// shortcut: selalu emulator dengan proyek `demo-`, ganti opsinya saat proyek Firebase asli dibuat.
Future<void> initFirebase() async {
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'demo',
      appId: '1:1234567890:android:abcdef123456',
      messagingSenderId: '1234567890',
      projectId: 'demo-jawalingo',
    ),
  );
  final host = _hostOverride.isNotEmpty
      ? _hostOverride
      : kIsWeb
      ? Uri.base.host
      : 'localhost';
  await FirebaseAuth.instance.useAuthEmulator(host, 9099);
  FirebaseFirestore.instance.useFirestoreEmulator(host, 8085);
}
