import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:simple_animations/simple_animations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class WelcomeSection extends StatelessWidget {
  const WelcomeSection({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
        final metadata = user?.userMetadata ?? {};

    final name =metadata['full_name']?.toString() ?? 'مستخدم بلاي زون';
    
    final colorScheme = Theme.of(context).colorScheme;
    final primaryColor = colorScheme.primary;

    final animation = MovieTween()
      ..tween(
        'headerX',
        Tween<double>(begin: 30, end: 0),
        duration: const Duration(seconds: 2),
        curve: Curves.easeOutCubic,
      )
      ..tween(
        'headerOpacity',
        Tween<double>(begin: 0, end: 1),
        duration: const Duration(seconds: 3),
        curve: Curves.easeOut,
      );

    return PlayAnimationBuilder<Movie>(
      tween: animation,
      duration: animation.duration,
      builder: (context, value, child) {
        final headerX = value.get('headerX') as double;

        final headerOpacity = value.get('headerOpacity') as double;

        return ListTile(
          title: Opacity(
            opacity: headerOpacity,
            child: Transform.translate(
              offset: Offset(headerX, 0),
              child: Text(
                'مرحبا بك كبتن ${name.split(' ').first}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          subtitle: Row(
            children: [
              FaIcon(FontAwesomeIcons.calendarDays, color: primaryColor, size: 12),
              const SizedBox(width: 10),
              Opacity(
                opacity: headerOpacity,
                child: Transform.translate(
                  offset: Offset(-30 * (headerX), 0),
                  child: Text(
                    DateFormat(
                      'EEEE، d MMMM yyyy',
                      'ar',
                    ).format(DateTime.now()),
                  ),
                ),
              ),
            ],
          ),

          trailing: Opacity(
            opacity: headerOpacity,
            child: Transform.translate(
              offset: Offset(30 * (headerX), 0),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(40),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: primaryColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'جاهز للمباراة',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
