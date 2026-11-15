import 'package:flutter/material.dart';
import 'package:playzone/features/auth/presentation/widgets/register/register_text_field.dart';
import 'package:playzone/features/auth/presentation/widgets/register/register_validators.dart';

class RegisterForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;

  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;

  final VoidCallback onRegister;

  const RegisterForm({
    super.key,
    required this.formKey,
    required this.nameController,
    required this.emailController,
    required this.phoneController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.onRegister,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // =========================
          // الاسم الكامل
          // =========================
      
          RegisterTextField(
            controller: nameController,
            labelText: 'الاسم الكامل',
            prefixIcon: Icons.person_outline,
            validator: RegisterValidators.name,
            textInputAction: TextInputAction.next,
          ),
      
          const SizedBox(height: 16),
      
          // =========================
          // البريد الإلكتروني
          // =========================
      
          RegisterTextField(
            controller: emailController,
            labelText: 'البريد الإلكتروني',
            prefixIcon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: RegisterValidators.email,
            isEmail: true,
            textInputAction: TextInputAction.next,
          ),
      
          const SizedBox(height: 16),
      
          // =========================
          // كلمة المرور
          // =========================
      
          RegisterTextField(
            controller: passwordController,
            labelText: 'كلمة المرور',
            prefixIcon: Icons.lock_outline,
            isPassword: true,
            validator: RegisterValidators.password,
            textInputAction: TextInputAction.next,
            
          ),
      
          const SizedBox(height: 16),
      
          // =========================
          // تأكيد كلمة المرور
          // =========================
      
          RegisterTextField(
            controller: confirmPasswordController,
            labelText: 'تأكيد كلمة المرور',
            prefixIcon: Icons.lock_reset_outlined,
            isPassword: true,
            validator: (value) {
              return RegisterValidators.confirmPassword(
                value,
                passwordController.text,
              );
            },
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => onRegister(),
          ),
      
          const SizedBox(height: 25),
        ],
      ),
    );
  }
}