import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/motion.dart';
import '../data/session.dart';
import '../domain/profile.dart';
import 'auth_form.dart';

/// Layar pembuka sekaligus tempat menunggu pemeriksaan sesi.
class WelcomePage extends ConsumerWidget {
  const WelcomePage({super.key});

  static const _checking = CircularProgressIndicator(semanticsLabel: 'Memeriksa akun');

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
            child: SvgPicture.asset(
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
                    SvgPicture.asset(
                      'assets/images/logo_utama.svg',
                      width: 268,
                      semanticsLabel: 'Jawalingo',
                    ),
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
                            child: SvgPicture.asset(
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
                              child: SvgPicture.asset(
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
                        AsyncValue(isLoading: true) => _checking,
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
                        AsyncValue(value: Profile()) => _checking,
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
