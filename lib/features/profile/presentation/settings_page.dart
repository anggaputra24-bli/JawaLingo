import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/confirm_page.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/link_card.dart';
import '../../auth/data/session.dart';
import '../../auth/domain/auth_validation.dart';
import '../../auth/presentation/auth_form.dart';
import '../../quiz/data/attempt_queue.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> with FormSubmission {
  late final _name = TextEditingController(text: ref.read(sessionProvider).value?.displayName);
  late final _email = TextEditingController(text: ref.read(sessionProvider).value?.email);
  String? _nameError;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _nameError = validateName(_name.text));
    final userId = ref.read(sessionProvider).value?.userId;
    if (_nameError != null || userId == null) return;
    final saved = await submit(
      () => ref.read(authRepositoryProvider).updateName(userId, _name.text),
    );
    if (saved && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Nama tersimpan.')));
    }
  }

  /// Hasil kuis yang belum terkirim akan ikut terhapus dari HP, jadi harus dikirim dulu.
  Future<void> _signOut() async {
    final queue = ref.read(attemptQueueProvider.notifier);
    final pending = (await ref.read(attemptQueueProvider.future)).pending != null;
    if (!mounted) return;
    final confirmed = pending
        ? await askConfirmation(
            context,
            title: 'Hasil kuis belum terkirim',
            message:
                'Keluar akan menghapus data akun ini dari HP. Kirim hasilnya dulu supaya XP-mu '
                'tercatat.',
            cancel: 'Batal',
            confirm: 'Kirim lalu keluar',
          )
        : await askConfirmation(
            context,
            title: 'Keluar dari akun?',
            message: 'Progresmu tetap tersimpan. Masuk kembali untuk melanjutkan latihan.',
            cancel: 'Batal',
            confirm: 'Keluar',
            pose: 'terima_kasih',
          );
    if (!confirmed || !mounted) return;
    await submit(() async {
      await queue.send();
      // Dibaca lagi karena antrean bisa terisi atau kosong selama konfirmasi terbuka.
      if (ref.read(attemptQueueProvider).value?.pending != null) return;
      await ref.read(authRepositoryProvider).signOut();
    });
    if (mounted && ref.read(attemptQueueProvider).value?.pending != null) {
      setState(
        () => formError =
            'Kamu belum keluar karena hasil kuis belum terkirim. Periksa koneksi, lalu coba lagi. '
            'Statusnya ada di Beranda.',
      );
    }
  }

  Future<void> _deleteAccount() async {
    final confirmed = await askConfirmation(
      context,
      title: 'Hapus akun ini?',
      message: 'Profil, XP, lencana, dan riwayat belajar akan dihapus permanen.',
      cancel: 'Batal',
      confirm: 'Hapus akun',
    );
    if (confirmed && mounted) context.go('/hapus-akun');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PageHeader(title: 'Pengaturan akun'),
            const SizedBox(height: 32),
            Center(
              child: Container(
                width: 88,
                height: 88,
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: AppColors.zamrud,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: SvgPicture.asset('assets/images/simbol.svg', excludeFromSemantics: true),
              ),
            ),
            const SizedBox(height: 40),
            if (formError != null) FormErrorBox(formError!),
            AppTextField(
              label: 'Nama tampilan',
              icon: 'user',
              controller: _name,
              errorText: _nameError,
              keyboardType: TextInputType.name,
              autofillHint: AutofillHints.name,
            ),
            const SizedBox(height: 24),
            AppTextField(label: 'Email', controller: _email, readOnly: true),
            const SizedBox(height: 36),
            AppButton(
              label: busy ? 'Memproses…' : 'Simpan perubahan',
              onPressed: busy ? null : _save,
            ),
            const SizedBox(height: 56),
            LinkCard(
              icon: const AppIcon('logout'),
              iconColor: AppColors.krem,
              label: 'Keluar dari akun',
              onTap: busy ? null : _signOut,
            ),
            const SizedBox(height: 16),
            LinkCard(
              icon: const AppIcon('x'),
              iconColor: AppColors.koral,
              label: 'Hapus akun',
              onTap: busy ? null : _deleteAccount,
            ),
          ],
        ),
      ),
    ),
  );
}
