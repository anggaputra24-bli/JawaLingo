import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'app_icon.dart';

/// Kolom input dengan label di atasnya. Kolom sandi mendapat tombol untuk melihat isinya.
class AppTextField extends StatefulWidget {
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
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  var _hidden = true;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Nama kolom sudah dibacakan bersama kolomnya.
      ExcludeSemantics(
        child: Text(
          widget.label,
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      const SizedBox(height: 7),
      Semantics(
        label: widget.label,
        child: TextField(
          controller: widget.controller,
          obscureText: widget.obscureText && _hidden,
          readOnly: widget.readOnly,
          keyboardType: widget.keyboardType,
          autofillHints: widget.autofillHint == null ? null : [widget.autofillHint!],
          style: Theme.of(context).textTheme.bodyLarge!
              .copyWith(color: widget.readOnly ? AppColors.redup : null),
          decoration: InputDecoration(
            hintText: widget.hint,
            errorText: widget.errorText,
            prefixIcon: widget.icon == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(left: 16, right: 12),
                    child: AppIcon(widget.icon!, size: 20),
                  ),
            prefixIconConstraints: const BoxConstraints(),
            suffixIcon: widget.obscureText
                ? IconButton(
                    tooltip: _hidden ? 'Tampilkan sandi' : 'Sembunyikan sandi',
                    onPressed: () => setState(() => _hidden = !_hidden),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      side: BorderSide.none,
                    ),
                    icon: AppIcon(_hidden ? 'eye' : 'eye_off', size: 22),
                  )
                : null,
          ),
        ),
      ),
    ],
  );
}
