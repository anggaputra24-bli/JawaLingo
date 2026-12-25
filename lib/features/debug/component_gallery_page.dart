import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/jati_bubble.dart';

const aksaraDasar = [('ꦲ', 'Ha'), ('ꦤ', 'Na'), ('ꦕ', 'Ca'), ('ꦫ', 'Ra'), ('ꦏ', 'Ka')];

const _images = [
  'logo_utama', 'simbol', 'ikon_bulat', //
  'jati_sapa', 'jati_kedip', 'jati_membaca', 'jati_berpikir', 'jati_berhasil', 'jati_terima_kasih',
  'lanskap', 'batik', 'wayang', 'gong', 'buku', 'kilau', 'percakapan', 'streak', 'xp',
  'lencana_langkah_pertama', 'lencana_rajin_sinau', 'lencana_penjelajah_jawa',
];

const _icons = [
  'home', 'book', 'dict', 'temple', 'user', 'arrow', 'back', 'next', 'x', 'tick', 'lock', //
  'search', 'edit', 'logout', 'clock', 'target', 'flag', 'chat', 'sun', 'redo', 'play', 'save',
];

/// Tidak ada di versi rilis: semua komponen bersama dalam satu layar.
class ComponentGalleryPage extends StatefulWidget {
  const ComponentGalleryPage({super.key});

  @override
  State<ComponentGalleryPage> createState() => _ComponentGalleryPageState();
}

class _ComponentGalleryPageState extends State<ComponentGalleryPage> {
  var _filter = 'Semua';
  var _tab = 0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 12),
      child: Text(title, style: text.titleMedium),
    );

    return Scaffold(
      bottomNavigationBar: AppBottomNav(
        currentIndex: _tab,
        onSelected: (i) => setState(() => _tab = i),
      ),
      body: SafeArea(
        // Column, bukan ListView, supaya tes tata letak memeriksa semua bagian sekaligus.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: 'Kembali',
                    onPressed: () => Navigator.maybePop(context),
                    icon: const AppIcon('back'),
                  ),
                  const SizedBox(width: 8),
                  IconButton(tooltip: 'Tutup', onPressed: () {}, icon: const AppIcon('x')),
                ],
              ),
              const SizedBox(height: 16),
              Text('Galeri komponen', style: text.headlineMedium),
              Text('Judul bagian', style: text.titleLarge),
              Text('Isi teks memakai DM Sans.', style: text.bodyMedium),
              Text('Teks sekunder memakai warna Redup.', style: text.bodySmall),
              Text('MISI 05 / TATA KRAMA', style: text.labelSmall),

              section('Aksara Jawa'),
              Wrap(
                spacing: 20,
                runSpacing: 8,
                children: [
                  for (final (glyph, latin) in aksaraDasar)
                    Column(
                      children: [
                        Text(glyph, style: text.headlineMedium),
                        Text(latin, style: text.bodySmall),
                      ],
                    ),
                ],
              ),

              section('Tombol'),
              AppButton(label: 'Lanjut belajar', icon: 'arrow', onPressed: () {}),
              const SizedBox(height: 12),
              AppButton(label: 'Tinjau jawaban', secondary: true, onPressed: () {}),
              const SizedBox(height: 12),
              const AppButton(label: 'Periksa jawaban', onPressed: null),

              section('Kolom input'),
              const AppTextField(
                label: 'Email',
                hint: 'nama@email.com',
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              const AppTextField(
                label: 'Kata sandi',
                obscureText: true,
                errorText: 'Belum bisa masuk. Periksa email dan kata sandi, lalu coba lagi.',
              ),

              section('Kartu'),
              AppCard(
                onTap: () {},
                child: Row(
                  children: [
                    const AppIcon('sun'),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('MISI 01 / LULUS', style: text.labelSmall),
                          Text('Salam dan sapaan', style: text.titleMedium),
                        ],
                      ),
                    ),
                    const AppIcon('next'),
                  ],
                ),
              ),

              section('Balon Jati'),
              const JatiBubble(
                'Siapa yang makan? Perhatikan lawan bicara dan orang yang melakukan tindakan. '
                'Bandingkan tiga situasi ini.',
              ),

              section('Progres'),
              const LinearProgressIndicator(value: 2 / 3, semanticsLabel: 'Soal 2 dari 3'),

              section('Chip filter'),
              Wrap(
                spacing: 8,
                children: [
                  for (final label in ['Semua', 'Ngoko', 'Krama', 'Budaya'])
                    ChoiceChip(
                      label: Text(label),
                      selected: _filter == label,
                      onSelected: (_) => setState(() => _filter = label),
                    ),
                ],
              ),

              section('Ikon'),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [for (final name in _icons) AppIcon(name)],
              ),

              section('Ilustrasi'),
              Container(
                color: AppColors.hutan,
                padding: const EdgeInsets.all(16),
                child: SvgPicture.asset('assets/images/logo_terang.svg', height: 40),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  for (final name in _images)
                    SvgPicture.asset('assets/images/$name.svg', width: 80, height: 80),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
