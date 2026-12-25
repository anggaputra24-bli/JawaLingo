import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'app_button.dart';

/// Meminta persetujuan satu layar penuh. Mengembalikan true hanya jika [confirm] dipilih.
Future<bool> askConfirmation(
  BuildContext context, {
  required String title,
  required String message,
  required String cancel,
  required String confirm,
  String pose = 'berpikir',
}) async {
  final confirmed = await Navigator.of(context, rootNavigator: true).push<bool>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => _ConfirmPage(
        title: title,
        message: message,
        cancel: cancel,
        confirm: confirm,
        pose: pose,
      ),
    ),
  );
  return confirmed ?? false;
}

class _ConfirmPage extends StatelessWidget {
  const _ConfirmPage({
    required this.title,
    required this.message,
    required this.cancel,
    required this.confirm,
    required this.pose,
  });

  final String title;
  final String message;
  final String cancel;
  final String confirm;
  final String pose;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.hutan,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final top = constraints.maxHeight * 0.45;
            return SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    height: top,
                    padding: const EdgeInsets.only(bottom: 44),
                    alignment: Alignment.bottomCenter,
                    child: SvgPicture.asset(
                      'assets/images/jati_$pose.svg',
                      height: top * 0.62,
                      excludeFromSemantics: true,
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    constraints: BoxConstraints(minHeight: constraints.maxHeight - top),
                    padding: const EdgeInsets.fromLTRB(screenPadding, 52, screenPadding, 40),
                    decoration: const BoxDecoration(
                      color: AppColors.kertas,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                    ),
                    child: Column(
                      children: [
                        Text(title, textAlign: TextAlign.center, style: text.headlineMedium),
                        const SizedBox(height: 24),
                        Text(
                          message,
                          textAlign: TextAlign.center,
                          style: text.bodyLarge!.copyWith(color: AppColors.redup),
                        ),
                        const SizedBox(height: 72),
                        AppButton(label: cancel, onPressed: () => Navigator.pop(context, false)),
                        const SizedBox(height: 18),
                        AppButton(
                          label: confirm,
                          secondary: true,
                          onPressed: () => Navigator.pop(context, true),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
