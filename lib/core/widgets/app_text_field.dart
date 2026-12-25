import 'package:material_ui/material_ui.dart';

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
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? errorText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? autofillHint;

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
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          autofillHints: autofillHint == null ? null : [autofillHint!],
          style: Theme.of(context).textTheme.bodyLarge,
          decoration: InputDecoration(hintText: hint, errorText: errorText),
        ),
      ],
    ),
  );
}
