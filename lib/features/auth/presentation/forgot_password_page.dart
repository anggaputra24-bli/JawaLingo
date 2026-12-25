import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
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
        title: 'Periksa email',
        subtitle:
            'Jika email terdaftar, petunjuk untuk mengganti kata sandi akan dikirim ke alamat '
            'tersebut.',
        onBack: context.pop,
        children: [
          SvgPicture.asset(
            'assets/images/jati_membaca.svg',
            height: 200,
            excludeFromSemantics: true,
          ),
          const SizedBox(height: 24),
          AppButton(label: 'Kembali ke halaman masuk', onPressed: context.pop),
        ],
      );
    }
    return AuthFormPage(
      title: 'Lupa kata sandi?',
      subtitle: 'Tulis email akunmu. Kami akan mengirim petunjuk untuk membuat kata sandi baru.',
      onBack: context.pop,
      children: [
        if (formError != null) FormErrorBox(formError!),
        AppTextField(
          label: 'Email',
          controller: _email,
          hint: 'nama@email.com',
          errorText: _emailError,
          keyboardType: TextInputType.emailAddress,
          autofillHint: AutofillHints.email,
        ),
        const SizedBox(height: 24),
        AppButton(label: busy ? 'Memproses…' : 'Kirim petunjuk', onPressed: busy ? null : _send),
      ],
    );
  }
}
