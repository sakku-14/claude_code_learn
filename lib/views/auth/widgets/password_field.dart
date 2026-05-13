import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class PasswordField extends HookWidget {
  const PasswordField({
    super.key,
    required this.controller,
    this.labelText = 'パスワード',
    this.validator,
    this.textInputAction,
  });

  final TextEditingController controller;
  final String labelText;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    final obscure = useState(true);
    return TextFormField(
      controller: controller,
      obscureText: obscure.value,
      validator: validator,
      textInputAction: textInputAction,
      decoration: InputDecoration(
        labelText: labelText,
        suffixIcon: IconButton(
          icon: Icon(
            obscure.value ? Icons.visibility_off : Icons.visibility,
          ),
          onPressed: () => obscure.value = !obscure.value,
        ),
      ),
    );
  }
}
