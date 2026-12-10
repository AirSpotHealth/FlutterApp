import 'report_form_controls.dart';
import 'package:material_ui/material_ui.dart';

/// Optional email field for follow-up contact.
class EmailField extends StatelessWidget {
  const EmailField({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return ReportFieldSurface(
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.emailAddress,
        decoration:
            reportTextDecoration('your@email.com', icon: Icons.email_outlined),
        onChanged: (value) {
          onChanged(value.isEmpty ? null : value);
        },
        validator: (value) {
          if (value != null && value.isNotEmpty) {
            if (!value.contains('@') || !value.contains('.')) {
              return 'Please enter a valid email address';
            }
          }
          return null; // Optional field
        },
      ),
    );
  }
}
