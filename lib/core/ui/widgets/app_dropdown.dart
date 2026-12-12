import 'package:material_ui/material_ui.dart';

import 'app_text_field.dart';

/// A labelled dropdown for picking one of [options], such as an enum value.
///
/// Wraps [DropdownButtonFormField] so it looks like [AppTextField] and works
/// with [Form] validation. Rebuilding with a new [value] selects it.
class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.label,
    required this.options,
    required this.optionLabel,
    required this.value,
    required this.onChanged,
    this.helperText,
    this.validator,
    this.noneLabel,
  });

  final String label;

  /// The values to choose from, in display order.
  final List<T> options;

  /// Text shown for an option.
  final String Function(T option) optionLabel;

  /// The selected option, or null for none.
  final T? value;

  /// Called with the chosen option. Null disables the dropdown.
  final ValueChanged<T?>? onChanged;

  final String? helperText;
  final FormFieldValidator<T>? validator;

  /// If set, the first entry clears the selection and shows this text, such
  /// as "No title".
  final String? noneLabel;

  @override
  Widget build(BuildContext context) {
    final noneLabel = this.noneLabel;

    return DropdownButtonFormField<T>(
      initialValue: value,
      onChanged: onChanged,
      validator: validator,
      isExpanded: true,
      decoration: InputDecoration(labelText: label, helperText: helperText),
      items: [
        if (noneLabel != null) DropdownMenuItem<T>(child: Text(noneLabel)),
        for (final option in options)
          DropdownMenuItem<T>(
            value: option,
            child: Text(optionLabel(option), overflow: TextOverflow.ellipsis),
          ),
      ],
    );
  }
}
