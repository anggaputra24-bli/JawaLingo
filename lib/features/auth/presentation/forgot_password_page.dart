import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../data/session.dart';
import '../domain/auth_validation.dart';
import 'auth_form.dart';

/// Lupa sandi; setelah terkirim, isinya berganti menjadi "Periksa email".
class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> with FormSubmission {
  final _email = TextEditingController();
  String? _emailError;
  var _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _emailError = validateEmail(_email.text));
    if (_emailError != null) return;
    final ok = await submit(() => ref.read(authRepositoryProvider).sendPasswordReset(_email.text));
    if (ok && mounted) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_sent) {
      return AuthFormPage(
        title: 'Pemulihan akun',
        children: [
          const SizedBox(height: 28),
          const AuthIntro(
            pose: 'terima_kasih',
            height: 246,
            title: 'Periksa emailmu',
            message:
                'Jika email terdaftar, kamu akan menerima petunjuk untuk membuat kata sandi baru. '
                'Cek juga folder spam.',
          ),
          const SizedBox(height: 96),
          AppButton(label: 'Kembali ke halaman masuk', onPressed: context.pop),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => setState(() => _sent = false),
            child: const Text('Gunakan email lain'),
          ),
        ],
      );
    }
    return AuthFormPage(
      title: 'Pemulihan akun',
      children: [
        const AuthIntro(
          pose: 'berpikir',
          height: 184,
          title: 'Lupa kata sandi?',
          message: 'Masukkan email akunmu untuk menerima tautan penggantian kata sandi.',
        ),
        const SizedBox(height: 48),
        if (formError != null) FormErrorBox(formError!),
        AppTextField(
          label: 'Email',
          controller: _email,
          hint: 'raka@example.com',
          errorText: _emailError,
          keyboardType: TextInputType.emailAddress,
          autofillHint: AutofillHints.email,
        ),
        const SizedBox(height: 48),
        AppButton(label: busy ? 'Memproses…' : 'Kirim tautan', onPressed: busy ? null : _send),
        const SizedBox(height: 16),
        TextButton(onPressed: context.pop, child: const Text('Kembali ke halaman masuk')),
      ],
    );
  }
}
