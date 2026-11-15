
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class SocialMediaWidget extends StatefulWidget {
  const SocialMediaWidget({super.key});

  static const String facebookUrl =
      'https://www.facebook.com/clasicohodeidah/';

  static const String instagramUrl =
      'https://www.instagram.com/clasicohodeidah/';

  static const String whatsappUrl =
      'https://wa.me/967775789980';

  @override
  State<SocialMediaWidget> createState() =>
      _SocialMediaWidgetState();
}

class _SocialMediaWidgetState extends State<SocialMediaWidget> {

  Future<void> _openUrl(String url) async {
    final Uri uri = Uri.parse(url);

    try {
      final bool opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تعذر فتح التطبيق'),
          ),
        );
      }
    } catch (e) {
    }
  }

  @override
  Widget build(BuildContext context) {

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
         Text(
          'تابع ملاعب كلاسيكو',
          style: Theme.of(context).textTheme.titleLarge
        ),
    
        const SizedBox(height: 6),
    
         Text(
          'تابعنا على مواقع التواصل الاجتماعي',
          style:Theme.of(context).textTheme.labelMedium
        ),
    
        const SizedBox(height: 18),
    
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
    
            _SocialItem(
              icon: FontAwesomeIcons.facebook,
              color: const Color(0xFF1877F2),
              title: 'Facebook',
              onTap: () => _openUrl(
                SocialMediaWidget.facebookUrl,
              ),
            ),
    
            _SocialItem(
              icon: FontAwesomeIcons.instagram,
              color: const Color(0xFFE1306C),
              title: 'Instagram',
              onTap: () => _openUrl(
                SocialMediaWidget.instagramUrl,
              ),
            ),
    
            
    
            _SocialItem(
              icon: FontAwesomeIcons.whatsapp,
              color: const Color(0xFF25D366),
              title: 'WhatsApp',
              onTap: () => _openUrl(
                SocialMediaWidget.whatsappUrl,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SocialItem extends StatelessWidget {
  final FaIconData icon;
  final Color color;
  final String title;
  final VoidCallback onTap;

  const _SocialItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: color,width: 1)
            ),
            child: Center(
              child: FaIcon(
                icon,
                color: color,
                size: 23,
              ),
            ),
          ),

          const SizedBox(height: 7),

          Text(
            title,
            style:  Theme.of(context).textTheme.bodySmall
          ),
        ],
      ),
    );
  }
}
