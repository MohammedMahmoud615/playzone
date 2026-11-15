class RegisterValidators {
  // =========================
  // التحقق من الاسم
  // =========================

static String? name(String? value) {
  final text = value?.trim() ?? '';

  if (text.isEmpty) {
    return 'الاسم مطلوب';
  }

  final names = text.split(RegExp(r'\s+'));

  if (names.length < 4) {
    return 'يرجى إدخال الاسم الرباعي';
  }
if (names.length > 5) {
  return 'يجب ألا يزيد الاسم عن 5 أجزاء';
}

  if (names.any((name) => name.length < 2)) {
    return 'يجب أن يكون كل جزء من الاسم حرفين على الأقل';
  }

  if (text.length > 100) {
    return 'الاسم طويل جداً';
  }

  return null;
}

  // =========================
  // التحقق من البريد
  // =========================

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال البريد الإلكتروني';
    }

    final emailRegex = RegExp(
      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
    );

    if (!emailRegex.hasMatch(value.trim())) {
      return 'البريد الإلكتروني غير صحيح';
    }

    return null;
  }

  // =========================
  // التحقق من كلمة المرور
  // =========================

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال كلمة المرور';
    }

    if (value.length < 6) {
      return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
    }

    return null;
  }

  // =========================
  // التحقق من تأكيد كلمة المرور
  // =========================

  static String? confirmPassword(
    String? value,
    String password,
  ) {
    if (value == null || value.isEmpty) {
      return 'يرجى تأكيد كلمة المرور';
    }

    if (value != password) {
      return 'كلمتا المرور غير متطابقتين';
    }

    return null;
  }
}