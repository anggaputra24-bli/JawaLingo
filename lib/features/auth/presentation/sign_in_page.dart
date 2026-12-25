import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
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
    title: 'Masuk',
    onBack: () => context.go('/pembuka'),
    children: [
      Center(
        child: Container(
          width: 78,
          height: 78,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.zamrud,
            borderRadius: BorderRadius.circular(20),
          ),
          child: SvgPicture.asset('assets/images/simbol.svg', semanticsLabel: 'Jawalingo'),
        ),
      ),
      const SizedBox(height: 36),
      Text(
        'Sugeng rawuh!',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: 44),
      if (formError != null) FormErrorBox(formError!),
      AppTextField(
        label: 'Email',
        icon: 'user',
        controller: _email,
        hint: 'raka@example.com',
        errorText: _emailError,
        keyboardType: TextInputType.emailAddress,
        autofillHint: AutofillHints.email,
      ),
      const SizedBox(height: 20),
      AppTextField(
        label: 'Kata sandi',
        icon: 'lock',
        controller: _password,
        errorText: _passwordError,
        obscureText: true,
        autofillHint: AutofillHints.password,
      ),
      const SizedBox(height: 8),
      Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: () => context.push('/lupa-sandi'),
          child: const Text('Lupa kata sandi?'),
        ),
      ),
      const SizedBox(height: 40),
      AppButton(label: busy ? 'Memproses…' : 'Masuk', onPressed: busy ? null : _signIn),
      const SizedBox(height: 14),
      AppButton(
        label: 'Buat akun baru',
        secondary: true,
        onPressed: busy ? null : () => context.push('/daftar'),
      ),
      const SizedBox(height: 24),
      TextButton(
        onPressed: () => context.push('/panduan'),
        child: const Text('Lihat panduan belajar'),
      ),
    ],
  );
}
