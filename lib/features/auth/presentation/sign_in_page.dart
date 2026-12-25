import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../data/session.dart';
import '../domain/auth_validation.dart';
import 'auth_form.dart';

class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key});

  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage> with FormSubmission {
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _signIn() {
    setState(() {
      _emailError = validateEmail(_email.text);
      _passwordError = validatePasswordFilled(_password.text);
    });
    if (_emailError != null || _passwordError != null) return;
    // Setelah berhasil, router berpindah sendiri mengikuti sesi.
    submit(
      () => ref.read(authRepositoryProvider).signIn(email: _email.text, password: _password.text),
    );
  }

  @override
  Widget build(BuildContext context) => AuthFormPage(
    title: 'Selamat datang!',
    subtitle: 'Lanjutkan perjalanan belajarmu.',
    onBack: () => context.go('/pembuka'),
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
      const SizedBox(height: 16),
      AppTextField(
        label: 'Kata sandi',
        controller: _password,
        errorText: _passwordError,
        obscureText: true,
        autofillHint: AutofillHints.password,
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          onPressed: () => context.push('/lupa-sandi'),
          child: const Text('Lupa kata sandi?'),
        ),
      ),
      const SizedBox(height: 12),
      AppButton(label: busy ? 'Memproses…' : 'Masuk', onPressed: busy ? null : _signIn),
      const SizedBox(height: 12),
      AppButton(
        label: 'Buat akun',
        secondary: true,
        onPressed: busy ? null : () => context.push('/daftar'),
      ),
    ],
  );
}
