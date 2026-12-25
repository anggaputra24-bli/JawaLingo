import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/page_header.dart';
import '../domain/auth_repository.dart';

/// Kerangka halaman masuk, daftar, dan pemulihan akun.
class AuthFormPage extends StatelessWidget {
  const AuthFormPage({super.key, required this.title, this.onBack, required this.children});

  final String title;
  final VoidCallback? onBack;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageHeader(title: title, onBack: onBack),
            const SizedBox(height: 32),
            ...children,
          ],
        ),
      ),
    ),
  );
}

/// Gambar Jati, judul, dan penjelasan di tengah.
class AuthIntro extends StatelessWidget {
  const AuthIntro({
    super.key,
    required this.pose,
    required this.height,
    required this.title,
    required this.message,
  });

  final String pose;
  final double height;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        SvgPicture.asset(
          'assets/images/jati_$pose.svg',
          height: height,
          excludeFromSemantics: true,
        ),
        const SizedBox(height: 32),
        Text(title, textAlign: TextAlign.center, style: text.headlineMedium),
        const SizedBox(height: 14),
        Text(
          message,
          textAlign: TextAlign.center,
          style: text.bodyLarge!.copyWith(color: AppColors.redup, height: 1.4),
        ),
      ],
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
