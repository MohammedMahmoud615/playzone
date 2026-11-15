import 'package:flutter/material.dart';

class RegisterTextField extends StatefulWidget {
  final TextEditingController controller;
  final String labelText;
  final IconData prefixIcon;

  final TextInputType? keyboardType;

  /// هل الحقل كلمة مرور؟
  final bool isPassword;

  /// هل نتحقق من أن الحقل إيميل؟
  final bool isEmail;

  /// هل نتحقق من أن الحقل رقم هاتف؟
  final bool isPhone;

  /// تحقق إضافي من الصفحة إذا احتجنا
  final String? Function(String?)? validator;

  final TextInputAction? textInputAction;

  final void Function(String)? onFieldSubmitted;

  const RegisterTextField({
    super.key,
    required this.controller,
    required this.labelText,
    required this.prefixIcon,
    this.keyboardType,
    this.isPassword = false,
    this.isEmail = false,
    this.isPhone = false,
    this.validator,
    this.textInputAction,
    this.onFieldSubmitted,
  });

  @override
  State<RegisterTextField> createState() => _RegisterTextFieldState();
}

class _RegisterTextFieldState extends State<RegisterTextField> {
  bool _obscurePassword = true;

  String? _validator(String? value) {
    final text = value?.trim() ?? '';

    // =========================
    // الحقل فارغ
    // =========================
    if (text.isEmpty) {
      return 'هذا الحقل مطلوب';
    }
    

    // =========================
    // التحقق من البريد الإلكتروني
    // =========================
    if (widget.isEmail) {
      final emailRegex = RegExp(
        r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
      );

      if (!emailRegex.hasMatch(text)) {
        return 'أدخل بريدًا إلكترونيًا صحيحًا';
      }
    }

    // =========================
    // التحقق من كلمة المرور
    // =========================
    if (widget.isPassword) {
      if (text.length < 6) {
        return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
      }
    }

    // =========================
    // Validator من الصفحة
    // =========================
    if (widget.validator != null) {
      return widget.validator!(value);
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,

autovalidateMode: AutovalidateMode.onUserInteraction,
      // التحقق
      validator: _validator,

      // إخفاء كلمة المرور
      obscureText: widget.isPassword && _obscurePassword,

      // نوع لوحة المفاتيح
      keyboardType: widget.keyboardType,

      // اتجاه النص
      textDirection: TextDirection.rtl,

      // حركة الكيبورد
      textInputAction:
          widget.textInputAction ??
          (widget.isPassword
              ? TextInputAction.done
              : TextInputAction.next),

      // عند الضغط على Done
      onFieldSubmitted: widget.onFieldSubmitted,

      // Autofill
      autofillHints: widget.isEmail
          ? const [AutofillHints.email]
          : widget.isPassword
              ? const [AutofillHints.password]
              : widget.isPhone
                  ? const [AutofillHints.telephoneNumber]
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

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
