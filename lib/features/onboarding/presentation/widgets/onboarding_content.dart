import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class OnboardingContent extends StatelessWidget {
  final String image;
  final String title;
  final String description;

  const OnboardingContent({
    super.key,
    required this.image,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
            Container(
              width: 100,
              height: 100,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Theme.of(context).colorScheme.primary,
                width: 1.5,
              ),
            ),
            child: const CircleAvatar(
              radius: 21,
              backgroundImage: AssetImage(
                'assets/images/images.png',
              ),
            ),
          ),
          SizedBox(height: 10,),
        Container(decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.only(bottomRight: Radius.circular(50),topLeft: Radius.circular(50),bottomLeft: Radius.circular(50),topRight: Radius.circular(150))

        ),
          child: SvgPicture.asset(
            image,
            height: 280,
            fit: BoxFit.contain,
            placeholderBuilder: (context) => const CircularProgressIndicator(
              color: Color(0xFF00E676),
            ),
          ),
        ),

          const SizedBox(height: 40),

          Text(
            title,
            textAlign: TextAlign.center,
            style:Theme.of(context).textTheme.displaySmall
          ),

          const SizedBox(height: 16),

          Text(
            description,
            textAlign: TextAlign.center,
            style:Theme.of(context).textTheme.bodyLarge

          ),
        ],
      ),
    );
  }
}