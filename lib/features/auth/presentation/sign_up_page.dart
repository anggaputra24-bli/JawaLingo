import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../data/session.dart';
import '../domain/auth_validation.dart';
import 'auth_form.dart';

class SignUpPage extends ConsumerStatefulWidget {
  const SignUpPage({super.key});

  @override
  ConsumerState<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SignUpPage> with FormSubmission {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmationError;

  @override
  void dispose() {
    for (final controller in [_name, _email, _password, _confirmation]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _signUp() {
    setState(() {
      _nameError = validateName(_name.text);
      _emailError = validateEmail(_email.text);
      _passwordError = validateNewPassword(_password.text);
      _confirmationError = validateConfirmation(_password.text, _confirmation.text);
    });
    final errors = [_nameError, _emailError, _passwordError, _confirmationError];
    if (errors.any((error) => error != null)) return;
    submit(
      () => ref
          .read(authRepositoryProvider)
          .signUp(name: _name.text, email: _email.text, password: _password.text),
    );
  }

  @override
  Widget build(BuildContext context) => AuthFormPage(
    title: 'Buat akun',
    subtitle: 'Simpan progres belajarmu bersama Jati.',
    onBack: context.pop,
    children: [
      if (formError != null) FormErrorBox(formError!),
      AppTextField(
        label: 'Nama',
        controller: _name,
        hint: 'Nama panggilanmu',
        errorText: _nameError,
        keyboardType: TextInputType.name,
        autofillHint: AutofillHints.name,
      ),
      const SizedBox(height: 16),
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
        hint: 'Minimal 6 karakter',
        errorText: _passwordError,
        obscureText: true,
        autofillHint: AutofillHints.newPassword,
      ),
      const SizedBox(height: 16),
      AppTextField(
        label: 'Ulangi kata sandi',
        controller: _confirmation,
        errorText: _confirmationError,
        obscureText: true,
        autofillHint: AutofillHints.newPassword,
      ),
      const SizedBox(height: 24),
      AppButton(label: busy ? 'Memproses…' : 'Daftar', onPressed: busy ? null : _signUp),
      const SizedBox(height: 12),
      AppButton(label: 'Sudah punya akun', secondary: true, onPressed: busy ? null : context.pop),
    ],
  );
}
