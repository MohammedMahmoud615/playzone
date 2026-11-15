import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class RegisterHeader extends StatelessWidget {
  const RegisterHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Lottie.asset('assets/animations/GOAL_Celebrate_Every_Win.json', width: 100, height: 100),
      ],
    );
  }
}