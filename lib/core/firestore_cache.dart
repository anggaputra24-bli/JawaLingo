import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

/// Seperti `document.snapshots()`, tetapi salinan di perangkat langsung dikirim lebih dulu.
///
/// Tanpa ini, saat offline Firestore menunggu sekitar 10 detik sebelum memakai salinannya.
Stream<DocumentSnapshot<Map<String, dynamic>>> watchCacheFirst(
  DocumentReference<Map<String, dynamic>> document,
) => Stream.multi((controller) async {
  StreamSubscription<void>? subscription;
  var cancelled = false;
  controller.onCancel = () {
    cancelled = true;
    return subscription?.cancel();
  };
  try {
    final cached = await document.get(const GetOptions(source: Source.cache));
    if (cached.exists && !cancelled) controller.add(cached);
  } on FirebaseException {
    // Belum ada salinan di perangkat ini.
  }
  if (cancelled) return;
  subscription = document.snapshots().listen(
    controller.add,
    onError: controller.addError,
    onDone: controller.close,
  );
});
