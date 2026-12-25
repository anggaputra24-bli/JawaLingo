import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_icon.dart';
import '../domain/auth_repository.dart';

/// Kerangka halaman masuk, daftar, dan lupa sandi.
class AuthFormPage extends StatelessWidget {
  const AuthFormPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onBack,
    required this.children,
  });

  final String title;
  final String subtitle;
  final VoidCallback onBack;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  tooltip: 'Kembali',
                  onPressed: onBack,
                  icon: const AppIcon('back'),
                ),
              ),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerLeft,
                child: SvgPicture.asset(
                  'assets/images/logo_utama.svg',
                  height: 34,
                  semanticsLabel: 'Jawalingo',
                ),
              ),
              const SizedBox(height: 20),
              Text(title, style: text.headlineMedium),
              const SizedBox(height: 4),
              Text(subtitle, style: text.bodyMedium!.copyWith(color: AppColors.redup)),
              const SizedBox(height: 24),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// Kotak pesan gagal; dibacakan pembaca layar begitu muncul.
class FormErrorBox extends StatelessWidget {
  const FormErrorBox(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.koral,
        borderRadius: BorderRadius.circular(cornerRadius),
      ),
      child: Text(
        message,
        style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppColors.salah),
      ),
    ),
  );
}

/// Status kirim formulir: mencegah ketukan ganda dan menampung pesan gagal.
mixin FormSubmission<T extends StatefulWidget> on State<T> {
  bool busy = false;
  String? formError;

  /// Mengembalikan true jika [action] berhasil.
  Future<bool> submit(Future<void> Function() action) async {
    // Diperiksa di sini juga karena dua ketukan bisa datang sebelum tombol digambar ulang.
    if (busy) return false;
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      formError = null;
    });
    String? failure;
    try {
      await action();
    } on AuthFailure catch (e) {
      failure = e.message;
    }
    if (mounted) {
      setState(() {
        busy = false;
        formError = failure;
      });
    }
    return failure == null;
  }
}
