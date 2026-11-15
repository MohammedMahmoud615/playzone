import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:playzone/features/auth/presentation/blocs/bloc/login_bloc.dart';

class RegisterButton extends StatelessWidget {
  final VoidCallback onPressed;

  const RegisterButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 55,
      width: double.infinity,
      child: BlocBuilder<LoginBloc, LoginState>(
        builder: (context, state) {
          final isLoading = state is RegisterLoading;

          return ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            child: isLoading
                ?Lottie.asset(
                    'assets/animations/Lodinge.json',
                    fit: BoxFit.contain,
                    repeat: true,
                  )
                : const Text(
                    'إنشاء الحساب',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          );
        },
      ),
    );
  }
}
