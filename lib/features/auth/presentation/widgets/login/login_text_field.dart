import 'package:flutter/material.dart';

class LoginTextField extends StatefulWidget {
  final TextEditingController controller;
  final bool isPassword;
  final String labelText;
  final IconData prefixIcon;
  final TextInputType? keyboardType;

  const LoginTextField({
    super.key,
    required this.controller,
    required this.labelText,
    required this.prefixIcon,
    this.isPassword = false,
    this.keyboardType,
  });

  @override
  State<LoginTextField> createState() => _LoginTextFieldState();
}

class _LoginTextFieldState extends State<LoginTextField> {
  bool _obscurePassword = true;

  String? _validator(String? value) {
    final text = value?.trim() ?? '';

    // التحقق من الفراغ
    if (text.isEmpty) {
      return 'هذا الحقل مطلوب';
    }

    // التحقق من الإيميل
    if (!widget.isPassword) {
      final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

      if (!emailRegex.hasMatch(text)) {
        return 'أدخل بريدًا إلكترونيًا صحيحًا';
      }
    }

    // التحقق من كلمة المرور
    if (widget.isPassword && text.length < 6) {
      return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,

      // تنفيذ التحقق مع كل تغيير
      autovalidateMode: AutovalidateMode.onUserInteraction,

      validator: _validator,

      obscureText: widget.isPassword ? _obscurePassword : false,

      keyboardType: widget.keyboardType,

      autofillHints: widget.isPassword
          ? const [AutofillHints.password]
          : const [AutofillHints.email],

      textDirection: TextDirection.ltr,

      textInputAction: widget.isPassword
          ? TextInputAction.done
          : TextInputAction.next,

      onFieldSubmitted: widget.isPassword
          ? (_) {
              FocusScope.of(context).unfocus();
            }
          : null,

      decoration: InputDecoration(
        labelText: widget.labelText,
        prefixIcon: Icon(widget.prefixIcon),

        suffixIcon: widget.isPassword
            ? IconButton(
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              )
            : null,

        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
