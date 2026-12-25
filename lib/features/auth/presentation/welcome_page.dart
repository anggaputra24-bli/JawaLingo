import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../data/session.dart';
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
            child: SvgPicture.asset(
              'assets/images/lanskap.svg',
              fit: BoxFit.fitWidth,
              excludeFromSemantics: true,
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(screenPadding, 24, screenPadding, 180),
                child: Column(
                  children: [
                    SvgPicture.asset(
                      'assets/images/jati_kedip.svg',
                      height: 240,
                      excludeFromSemantics: true,
                    ),
                    const SizedBox(height: 8),
                    SvgPicture.asset(
                      'assets/images/logo_utama.svg',
                      width: 220,
                      semanticsLabel: 'Jawalingo',
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Sinau Basa, Nguri-uri Budaya',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium!
                          .copyWith(color: AppColors.soga, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 28),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 280),
                      child: switch (session) {
                        AsyncValue(isLoading: true) => const CircularProgressIndicator(
                          semanticsLabel: 'Memeriksa akun',
                        ),
                        AsyncValue(hasError: true) => Column(
                          children: [
                            const FormErrorBox('Data akunmu belum bisa dimuat.'),
                            AppButton(
                              label: 'Coba lagi',
                              onPressed: () => ref.invalidate(sessionProvider),
                            ),
                          ],
                        ),
                        _ => AppButton(
                          label: 'Mulai',
                          icon: 'arrow',
                          onPressed: () => context.go('/masuk'),
                        ),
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
