import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// A labelled single-line text field for forms.
///
/// Wraps [TextFormField] so fields look the same everywhere and work with
/// [Form] validation.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.initialValue,
    this.hint,
    this.helperText,
    this.prefixIcon,
    this.suffix,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction,
    this.focusNode,
    this.autofocus = false,
    this.enabled = true,
    this.isRequired = false,
  });

  /// Shown above the text, or inside the field while it is empty.
  final String label;

  final TextEditingController? controller;

  /// Starting text, when there is no [controller].
  final String? initialValue;

  /// Example input, shown while the field is empty and focused.
  final String? hint;

  /// Help text below the field.
  final String? helperText;

  final IconData? prefixIcon;

  /// A widget after the text, such as a unit or a clear button.
  final Widget? suffix;

  /// Returns an error message for invalid input, or null.
  final FormFieldValidator<String>? validator;

  final ValueChanged<String>? onChanged;

  /// Called when the user presses Enter.
  final ValueChanged<String>? onSubmitted;

  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool enabled;

  /// Whether the field must be filled in. Marks the label with `*`; pair it
  /// with a [validator] that rejects empty input.
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    final prefixIcon = this.prefixIcon;

    return TextFormField(
      controller: controller,
      initialValue: initialValue,
      focusNode: focusNode,
      autofocus: autofocus,
      enabled: enabled,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      textInputAction: textInputAction,
      validator: validator,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
        labelText: isRequired ? '$label *' : label,
        hintText: hint,
        helperText: helperText,
        prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, size: 20),
        suffix: suffix,
      ),
    );
  }
}
