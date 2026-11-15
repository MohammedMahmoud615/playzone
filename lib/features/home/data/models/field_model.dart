import 'package:playzone/features/home/domain/entities/field_entity.dart';

class FieldModel extends FieldEntity {
  const FieldModel({
    super.id,
    required super.name,
    required super.imageUrl,
    super.description,
    required super.pricePerHour,
    required super.openingTime,
    required super.closingTime,
    required super.workingDays,
    super.address,
    super.phone,
    super.isActive,
  });

  factory FieldModel.fromJson(Map<String, dynamic> json) {
    return FieldModel(
      id: json['id']?.toString(),
      name: json['name']?.toString() ?? '',
      imageUrl: json['image_url']?.toString() ?? '',
      description: json['description']?.toString(),
      pricePerHour: (json['price_per_hour'] as num?)?.toDouble() ?? 0.0,
      openingTime: json['opening_time']?.toString() ?? '06:00',
      closingTime: json['closing_time']?.toString() ?? '23:00',
      workingDays: List<int>.from(json['working_days'] ?? const []),
      address: json['address']?.toString(),
      phone: json['phone']?.toString(),
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'image_url': imageUrl,
      'description': description,
      'price_per_hour': pricePerHour,
      'opening_time': openingTime,
      'closing_time': closingTime,
      'working_days': workingDays,
      'address': address,
      'phone': phone,
      'is_active': isActive,
    };
  }
}