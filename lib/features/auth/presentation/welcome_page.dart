import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_svg.dart';
import '../../../core/widgets/motion.dart';
import '../data/session.dart';
import '../domain/profile.dart';
import 'auth_form.dart';

/// Layar pembuka sekaligus tempat menunggu pemeriksaan sesi.
class WelcomePage extends ConsumerWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    return Scaffold(
      backgroundColor: AppColors.mentega,
      body: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AppSvg(
              'assets/images/lanskap.svg',
              fit: BoxFit.fitWidth,
              excludeFromSemantics: true,
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(screenPadding, 24, screenPadding, 190),
                child: Column(
                  children: [
                    AppSvg('assets/images/logo_utama.svg', width: 268, semanticsLabel: 'Jawalingo'),
                    const SizedBox(height: 12),
                    Text(
                      'Sinau Basa, Nguri-uri Budaya',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge!
                          .copyWith(color: AppColors.soga, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: 300,
                      height: 325,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          MoveOnce(
                            Motion.sway,
                            child: AppSvg(
                              'assets/images/jati_kedip.svg',
                              height: 325,
                              excludeFromSemantics: true,
                            ),
                          ),
                          for (final (left, right, top) in [(0.0, null, 50.0), (null, 0.0, 0.0)])
                            Positioned(
                              left: left,
                              right: right,
                              top: top,
                              child: AppSvg(
                                'assets/images/kilau.svg',
                                width: 46,
                                excludeFromSemantics: true,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 280),
                      child: switch (session) {
                        AsyncValue(isLoading: true) => const _Checking(),
                        AsyncValue(hasError: true) => Column(
                          children: [
                            const FormErrorBox('Data akunmu belum bisa dimuat.'),
                            AppButton(
                              label: 'Coba lagi',
                              onPressed: () => ref.invalidate(sessionProvider),
                            ),
                          ],
                        ),
                        // Beranda sedang dibuka: tombol Mulai tidak boleh berkedip.
                        AsyncValue(value: Profile()) => const _Checking(),
                        _ => AppButton(label: 'Mulai', onPressed: () => context.go('/masuk')),
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Menunggu profil. Firestore terus mencoba tanpa memberi error saat server tidak terjangkau, jadi
/// setelah 10 detik pengguna diberi tahu.
class _Checking extends ConsumerStatefulWidget {
  const _Checking();

  @override
  ConsumerState<_Checking> createState() => _CheckingState();
}

class _CheckingState extends ConsumerState<_Checking> {
  late Timer _timer;
  var _late = false;

  Timer _start() => Timer(const Duration(seconds: 10), () => setState(() => _late = true));

  @override
  void initState() {
    super.initState();
    _timer = _start();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _retry() {
    ref.invalidate(sessionProvider);
    setState(() => _late = false);
    _timer = _start();
  }

  @override
  Widget build(BuildContext context) => _late
      ? Column(
          children: [
            const FormErrorBox('Server belum terjangkau. Periksa koneksimu, lalu coba lagi.'),
            AppButton(label: 'Coba lagi', onPressed: _retry),
          ],
        )
      : const CircularProgressIndicator(semanticsLabel: 'Memeriksa akun');
}
