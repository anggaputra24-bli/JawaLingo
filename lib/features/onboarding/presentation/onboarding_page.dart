import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/xp_pill.dart';
import '../../auth/data/session.dart';
import '../../auth/presentation/auth_form.dart';

const _steps = [
  (
    AppIcon('chat'),
    'Belajar Bahasa Jawa',
    'Pelajari kosakata Ngoko dan Krama dalam kehidupan sehari-hari.',
  ),
  (AppIcon('target'), 'Jelajahi Budaya Jawa', 'Kenali batik, wayang, gamelan, dan tradisi Jawa.'),
  (XpStar(), 'Selesaikan Misi', 'Ikuti kuis, kumpulkan XP, dan raih berbagai lencana.'),
];

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> with FormSubmission {
  /// "Lewati" dan "Ayo belajar" sama-sama menandai pengenalan selesai; router lalu membuka Beranda.
  void _finish() {
    final profile = ref.read(sessionProvider).value;
    if (profile == null) return;
    submit(() => ref.read(authRepositoryProvider).completeOnboarding(profile.userId));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(screenPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SvgPicture.asset(
                          'assets/images/logo_utama.svg',
                          height: 30,
                          semanticsLabel: 'Jawalingo',
                        ),
                        TextButton(onPressed: busy ? null : _finish, child: const Text('Lewati')),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: SizedBox(
                        height: 255,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            SvgPicture.asset(
                              'assets/images/lanskap.svg',
                              fit: BoxFit.cover,
                              excludeFromSemantics: true,
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: SvgPicture.asset(
                                'assets/images/jati_sapa.svg',
                                excludeFromSemantics: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Kenalin, aku Jati!',
                      textAlign: TextAlign.center,
                      style: text.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Aku akan menemanimu menjelajahi bahasa dan budaya Jawa dengan cara yang seru '
                      'melalui 3 tahapan pembelajaran berikut:',
                      textAlign: TextAlign.center,
                      style: text.bodyMedium!.copyWith(color: AppColors.redup),
                    ),
                    const SizedBox(height: 20),
                    for (final (icon, title, description) in _steps)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            IconTile(size: 52, child: icon),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(title, style: text.titleMedium),
                                  Text(description, style: text.bodySmall),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(screenPadding, 8, screenPadding, 20),
              child: Column(
                children: [
                  if (formError != null) FormErrorBox(formError!),
                  AppButton(label: 'Ayo belajar', onPressed: busy ? null : _finish),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
