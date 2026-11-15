import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:playzone/features/auth/domain/entities/register_entuty.dart';
import 'package:playzone/features/auth/presentation/blocs/bloc/login_bloc.dart';
import 'package:playzone/features/auth/presentation/pages/verify_email_page.dart';
import 'package:playzone/features/auth/presentation/widgets/register/register_button.dart';
import 'package:playzone/features/auth/presentation/widgets/register/register_form.dart';
import 'package:playzone/injection_container.dart';
import 'package:playzone/widget/shwo.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }

  // =========================
  // إنشاء الحساب
  // =========================

  void _register() {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    context.read<LoginBloc>().add(
      Register(
        register: RegisterEntity(
          fullName: _nameController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
          password: _passwordController.text,
          confirmPassword: _confirmPasswordController.text,
          role: 'owner',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocListener<LoginBloc, LoginState>(
        listener: (context, state) {
          // =========================
          // تم إنشاء الحساب
          // =========================

          if (state is RegisterLoaded) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider<LoginBloc>(
                  create: (_) => sl<LoginBloc>(),
                  child: VerifyEmailPage(email: _emailController.text.trim()),
                ),
              ),
            );
          }
          // =========================
          // لا يوجد إنترنت
          // =========================
          else if (state is RegisterNoInternet) {
            Show.dialog(
              context: context,
              title: 'لا يوجد اتصال',
              content: 'تأكد من اتصال جهازك بالإنترنت ثم حاول مرة .',
              icon: "assets/animations/404_error_page_with_cat.json",
            );
          }
          // =========================
          // خطأ في التسجيل
          // =========================
      else if (state is RegisterError) {
  // استخراج عدد الثواني من رسالة الخطأ
  final match = RegExp(
    r'(\d+)\s*ثانية',
  ).firstMatch(state.message);

  final seconds = int.tryParse(match?.group(1) ?? '') ?? 0;



  Show.dialog(
    context: context,
    title: 'عذراً',
    content: state.message,
    icon: 'assets/animations/404_error_page_with_cat.json',
    waitSeconds: seconds,
  );
}
        },
        child: Scaffold(
          appBar: AppBar(
            title: const Text(
              'إنشاء حساب',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // =========================
                  // Lottie
                  // =========================
                  SizedBox(
                    height: 150,
                    child: Lottie.asset(
                      'assets/animations/GOAL_Celebrate_Every_Win.json',
                      fit: BoxFit.contain,
                    ),
                  ),

                  const SizedBox(height: 5),

                  // =========================
                  // العنوان
                  // =========================
                  const Text(
                    'أنشئ حسابك',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    'أنشئ حسابك وابدأ بإدارة ملعبك بسهولة',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),

                  const SizedBox(height: 25),

                  // =========================
                  // الحقول
                  // =========================
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: RegisterForm(
                      formKey: _formKey,
                      nameController: _nameController,
                      emailController: _emailController,
                      phoneController: _phoneController,
                      passwordController: _passwordController,
                      confirmPasswordController: _confirmPasswordController,
                      onRegister: _register,
                    ),
                  ),

                  const SizedBox(height: 25),

                  // =========================
                  // زر إنشاء الحساب
                  // =========================
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: RegisterButton(onPressed: _register),
                  ),

                  const SizedBox(height: 18),

                  // =========================
                  // تسجيل الدخول
                  // =========================
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'لديك حساب بالفعل؟',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text(
                          'تسجيل الدخول',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
