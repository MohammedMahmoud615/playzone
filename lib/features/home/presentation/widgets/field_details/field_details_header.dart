import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:playzone/core/theme/app_colors.dart';
import 'package:playzone/features/home/domain/entities/field_entity.dart';

class FieldDetailsHeader extends StatelessWidget {
  final FieldEntity field;

  const FieldDetailsHeader({super.key, required this.field});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    

    return SizedBox(
      height: 260,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // صورة الملعب مع Hero
          Hero(
            tag: 'field_image_${field.id}',
            child: field.imageUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: field.imageUrl,
                    width: double.infinity,
                    height: 260,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => _placeholder(),
                    errorWidget: (context, url, error) => _placeholder(),
                  )
                : Image.asset(
                    'assets/images/unnamed.webp',
                    width: double.infinity,
                    height: 260,
                    fit: BoxFit.cover,
                  ),
          ),

          // التدرج الأسود أسفل الصورة لظهور النص بوضوح
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.1),
                  Colors.black.withValues(alpha: 0.8),
                ],
              ),
            ),
          ),

          // حالة الملعب
          Positioned(
            top: 10,
            left: 10,
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.background.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(50),
                border: Border.all(
                  color:field.isActive? Colors.green:Theme.of(context).colorScheme.error,
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Text(
                field.isActive ? 'متاح اليوم' : 'غير متاح',
                style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold)
              ),
            ),
          ),

          // زر الرجوع
          Positioned(
            top: 12,
            right: 12,
            child: CircleAvatar(
              backgroundColor: Colors.black.withValues(alpha: 0.45),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),

          // اسم الملعب وعنوانه
          Positioned(
            right: 20,
            left: 20,
            bottom: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  field.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                if (field.address != null && field.address!.isNotEmpty)
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: AppColors.secondary,
                        size: 18,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          field.address!,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: AppColors.surface,
      width: double.infinity,
      height: 260,
      child: const Center(
        child: Icon(Icons.sports_soccer, size: 70, color: AppColors.primary),
      ),
    );
  }
}
