import 'package:vedx_frontend/shared/form/form_fields_config.dart';

class FormSection {
  final String title;
  final String description;
  final String? prefix;
  final List<FormElement> fields;

  const FormSection({
    required this.title,
    required this.description,
    this.prefix,
    required this.fields,
  });
}
