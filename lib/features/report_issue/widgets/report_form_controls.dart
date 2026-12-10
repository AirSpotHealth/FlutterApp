import 'package:material_ui/material_ui.dart';

/// Shared field surface for text entry and attachment previews.
class ReportFieldSurface extends StatelessWidget {
  const ReportFieldSurface({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2))
            ]),
        child: child,
      );
}

InputDecoration reportTextDecoration(String hint, {IconData? icon}) =>
    InputDecoration(
      contentPadding: const EdgeInsets.all(16),
      border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          borderSide: BorderSide.none),
      filled: true,
      fillColor: Colors.white,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon),
    );

class ReportDropdown<T> extends StatelessWidget {
  const ReportDropdown(
      {super.key,
      required this.value,
      required this.hint,
      required this.items,
      required this.onChanged,
      this.selectedItemBuilder,
      this.prefix});
  final T? value;
  final String hint;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final DropdownButtonBuilder? selectedItemBuilder;
  final Widget? prefix;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2))
            ]),
        child: DropdownButtonFormField<T>(
          initialValue: value,
          isExpanded: true,
          icon:
              const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey),
          decoration: InputDecoration(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
              filled: true,
              fillColor: Colors.white,
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey[400], fontSize: 15),
              prefixIcon: prefix,
              prefixIconConstraints: prefix == null
                  ? null
                  : const BoxConstraints(minWidth: 0, minHeight: 0)),
          style: const TextStyle(
              color: Colors.black87, fontSize: 15, fontWeight: FontWeight.w500),
          dropdownColor: Colors.white,
          items: items,
          onChanged: onChanged,
          selectedItemBuilder: selectedItemBuilder,
        ),
      );
}
