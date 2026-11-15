import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:playzone/features/auth/domain/entities/login_entity.dart';
import 'package:playzone/features/auth/presentation/blocs/bloc/login_bloc.dart';
import 'package:playzone/features/auth/presentation/pages/register_page.dart';
import 'package:playzone/features/auth/presentation/widgets/login/login_filled_button.dart';
import 'package:playzone/features/auth/presentation/widgets/login/login_header.dart';
import 'package:playzone/features/auth/presentation/widgets/login/login_text_field.dart';
import 'package:playzone/features/home/presentation/pages/main_screen.dart';
import 'package:playzone/injection_container.dart';
import 'package:playzone/widget/shwo.dart';
import 'package:simple_animations/simple_animations.dart';
import 'package:url_launcher/url_launcher.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // مفتاح الـ Form للتحقق من الحقول
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
  Future<void> _contactAdminWhatsApp() async {
  const phone = '967737856153';

  const message =
      'مرحباً، حسابي في انتظار الحذف وأريد الاستفسار عن طلب إعادة الحساب.';

  final url = Uri.parse(
    'https://wa.me/$phone?text=${Uri.encodeComponent(message)}',
  );

  try {
    final launched = await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    );

    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر فتح واتساب، حاول مرة أخرى.'),
        ),
      );
    }
  } catch (e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ أثناء فتح واتساب: $e')),
      );
    }
  }
}

  Widget _animatedItem({required Widget child, required Duration delay}) {
    return PlayAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 800),
      delay: delay,
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  void _submitLogin() {
    // التحقق من الحقول
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    // جلب البيانات
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    context.read<LoginBloc>().add(
      LoginSubmitted(
        login: LoginEntity(email: email, password: password),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocListener<LoginBloc, LoginState>(
      listener: (context, state) {
        // =========================
        // تسجيل الدخول نجح
        // =========================
        if (state is LoginLoaded) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const MainScreen()),
          );
        }

        // =========================
        // لا يوجد إنترنت
        // =========================
        if (state is LoginNoInternet) {
          Show.dialog(
            context: context,
            title: 'لا يوجد اتصال',
            content: 'تأكد من اتصال جهازك بالإنترنت ثم حاول مرة أخرى.',
            icon:"assets/animations/404_error_page_with_cat.json",
          );
        }

        // =========================
        // خطأ في تسجيل الدخول
        // =========================
      if (state is LoginError) {
  final isDeletionPending =
      state.message.contains('ACCOUNT_DELETION_PENDING') ||
      state.message.contains('انتظار الحذف');

  if (isDeletionPending) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Directionality(textDirection: TextDirection.rtl,
          child: AlertDialog(
            title:  Text(
              'الحساب في انتظار الحذف', 
               style: Theme.of(context).textTheme.titleLarge,

              textAlign: TextAlign.start,
            ),
            content:  Text(
              'تم تعليق حسابك بناءً على طلب حذف الحساب.\n\n'
              'إذا كنت تريد الاستفسار أو إلغاء الطلب، '
              'يمكنك التواصل مع الإدارة عبر واتساب.',
              style: Theme.of(context).textTheme.labelMedium,
              textAlign: TextAlign.start,
            ),
            actionsAlignment: MainAxisAlignment.center,
            actions: [
              ElevatedButton.icon(
                onPressed: () async {
                  Navigator.pop(dialogContext);
                  await _contactAdminWhatsApp();
                },
                icon: const Icon(Icons.chat_sharp),
                label: const Text('التواصل عبر واتساب'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white,
                ),
              ),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('إغلاق'),
                ),
              ),
            ],
          ),
        );
      },
    );
  } else {
    Show.dialog(
      context: context,
      title: 'خطأ في تسجيل الدخول',
      content: state.message,
      icon: "assets/animations/RejectDocumentFiles.json",
    );
  }
}
      },
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 32,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // Header
                        _animatedItem(
                          delay: const Duration(milliseconds: 0),
                          child: const LoginHeader(),
                        ),

                        const SizedBox(height: 40),

                        // Email
                        _animatedItem(
                          delay: const Duration(milliseconds: 150),
                          child: LoginTextField(
                            controller: _emailController,
                            labelText: 'البريد الإلكتروني',
                            prefixIcon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Password
                        _animatedItem(
                          delay: const Duration(milliseconds: 300),
                          child: LoginTextField(
                            controller: _passwordController,
                            labelText: 'كلمة المرور',
                            prefixIcon: Icons.lock_outline,
                            isPassword: true,
                          ),
                        ),
                        _animatedItem(
                          delay: const Duration(milliseconds: 450),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              TextButton(
                                onPressed: () => Navigator.push(
                                  context,
                                  DialogRoute(
                                    context: context,
                                    builder: (context) =>
                                        BlocProvider<LoginBloc>(
                                          create: (_) => sl<LoginBloc>(),
                                          child: RegisterPage(),
                                        ),
                                  ),
                                ),
                                child: const Text('إنشاء حساب'),
                              ),
                              const Text('ليس لديه حساب؟'),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Login Button
                        _animatedItem(
                          delay: const Duration(milliseconds: 450),
                          child: BlocBuilder<LoginBloc, LoginState>(
                            builder: (context, state) {
                              final isLoading = state is LoginLoading;

                              return LoginFilledButton(
                                isLoading: isLoading,
                                onPressed: isLoading ? null : _submitLogin,
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
