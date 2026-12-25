import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'app_icon.dart';

/// Kolom input dengan label di atasnya.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.errorText,
    this.obscureText = false,
    this.keyboardType,
    this.autofillHint,
    this.icon,
    this.readOnly = false,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? errorText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? autofillHint;
  final String? icon;
  final bool readOnly;

  @override
  // Label dan kolom digabung supaya pembaca layar menyebut nama kolomnya.
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 7),
        TextField(
          controller: controller,
          obscureText: obscureText,
          readOnly: readOnly,
          keyboardType: keyboardType,
          autofillHints: autofillHint == null ? null : [autofillHint!],
          style: Theme.of(context).textTheme.bodyLarge!
              .copyWith(color: readOnly ? AppColors.redup : null),
          decoration: InputDecoration(
            hintText: hint,
            errorText: errorText,
            prefixIcon: icon == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(left: 16, right: 12),
                    child: AppIcon(icon!, size: 20),
                  ),
            prefixIconConstraints: const BoxConstraints(),
          ),
        ),
      ],
    ),
  );
}
