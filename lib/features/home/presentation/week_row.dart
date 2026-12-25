import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/wib_date.dart';
import '../../../core/widgets/app_icon.dart';
import '../../quiz/domain/progress.dart';

const _dayNames = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];

/// Hari belajar pada minggu berjalan, Senin sampai Minggu dalam WIB.
class WeekRow extends StatelessWidget {
  const WeekRow({super.key, required this.progress, required this.now});

  final Progress progress;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final today = wibDate(now);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    // Tujuh kolom tidak muat pada teks 150%; keterangan lengkapnya ada di label pembaca layar.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Row(
        children: [
          for (final (i, name) in _dayNames.indexed)
            Expanded(
              child: _Day(
                name: name,
                date: monday.add(Duration(days: i)),
                today: today,
                studied: progress.studyDates.contains(monday.add(Duration(days: i))),
              ),
            ),
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.name, required this.date, required this.today, required this.studied});

  final String name;
  final DateTime date;
  final DateTime today;
  final bool studied;

  @override
  Widget build(BuildContext context) {
    final isToday = date == today;
    final small = Theme.of(context).textTheme.bodySmall!;
    final status = studied
        ? 'sudah belajar'
        : date.isAfter(today)
        ? 'belum tiba'
        : 'belum belajar';
    return Semantics(
      label: '$name${isToday ? ', hari ini' : ''}, $status',
      excludeSemantics: true,
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              name.substring(0, 3),
              style: small.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: 34,
            height: 34,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: studied
                  ? AppColors.zamrud
                  : isToday
                  ? AppColors.mentega
                  : AppColors.pudar,
              border: isToday ? Border.all(color: AppColors.jingga, width: 2) : null,
            ),
            child: FittedBox(
              child: studied
                  ? const AppIcon('tick', color: AppColors.putih)
                  : isToday
                  ? SvgPicture.asset('assets/images/streak.svg')
                  : Text('${date.day}', style: small),
            ),
          ),
        ],
      ),
    );
  }
}
