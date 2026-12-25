import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../auth/data/session.dart';
import '../../auth/domain/auth_validation.dart';
import '../../auth/presentation/auth_form.dart';
import '../../quiz/data/attempt_queue.dart';

/// Verifikasi ulang sebelum menghapus akun. Jika penghapusan terhenti di tengah, router selalu
/// membuka halaman ini supaya pengguna bisa melanjutkannya.
class DeleteAccountPage extends ConsumerStatefulWidget {
  const DeleteAccountPage({super.key});

  @override
  ConsumerState<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends ConsumerState<DeleteAccountPage> with FormSubmission {
  final _password = TextEditingController();
  String? _passwordError;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    setState(() => _passwordError = validatePasswordFilled(_password.text));
    final userId = ref.read(sessionProvider).value?.userId;
    if (_passwordError != null || userId == null) return;
    final repository = ref.read(authRepositoryProvider);
    final store = ref.read(pendingAttemptStoreProvider);
    // Setelah berhasil, router membuka halaman masuk mengikuti sesi.
    await submit(() async {
      await repository.deleteAccount(_password.text);
      await store.clear(userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final unfinished = !busy && (ref.watch(sessionProvider).value?.deleting ?? false);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !busy && !unfinished) context.go('/profil');
      },
      child: AuthFormPage(
        title: 'Hapus akun',
        onBack: () => Navigator.maybePop(context),
        children: [
          AuthIntro(
            pose: 'berpikir',
            height: 184,
            title: unfinished ? 'Penghapusan belum selesai' : 'Pastikan ini kamu',
            message: unfinished
                ? 'Sebagian data sudah terhapus. Masukkan kata sandimu untuk menyelesaikannya.'
                : 'Masukkan kata sandimu untuk menghapus akun. Data yang terhapus tidak bisa '
                      'dikembalikan.',
          ),
          const SizedBox(height: 40),
          if (formError != null) FormErrorBox(formError!),
          AppTextField(
            label: 'Kata sandi',
            icon: 'lock',
            controller: _password,
            errorText: _passwordError,
            obscureText: true,
            autofillHint: AutofillHints.password,
          ),
          const SizedBox(height: 40),
          AppButton(
            label: busy
                ? 'Menghapus…'
                : unfinished
                ? 'Lanjutkan penghapusan'
                : 'Hapus permanen',
            onPressed: busy ? null : _delete,
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: busy
                ? null
                : unfinished
                ? () => submit(ref.read(authRepositoryProvider).signOut)
                : () => context.go('/profil'),
            child: Text(unfinished ? 'Keluar dulu' : 'Batal'),
          ),
        ],
      ),
    );
  }
}
