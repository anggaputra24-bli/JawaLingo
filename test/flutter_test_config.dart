import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jawalingo/core/content/content.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_progress_repository.dart';

/// Memuat fon asli; tanpa ini tes memakai fon kotak dan ukuran teksnya keliru.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  const fonts = {
    'Poppins': ['Poppins-Bold'],
    'DMSans': ['DMSans-Regular', 'DMSans-Medium', 'DMSans-SemiBold', 'DMSans-Bold'],
    'NotoSansJavanese': ['NotoSansJavanese'],
  };
  for (final MapEntry(key: family, value: files) in fonts.entries) {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(rootBundle.load('assets/fonts/$file.ttf'));
    }
    await loader.load();
  }
  testContent = await Content.load(rootBundle.loadString);
  SharedPreferences.setMockInitialValues({});
  await testMain();
}
