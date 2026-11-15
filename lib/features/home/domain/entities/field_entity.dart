import 'package:equatable/equatable.dart';

class FieldEntity extends Equatable {
  final String? id;
  final String name;
  final String imageUrl;
  final String? description;
  final double pricePerHour;
  final String openingTime;
  final String closingTime;
  final List<int> workingDays;
  final String? address;
  final String? phone;
  final bool isActive;

  const FieldEntity({
    this.id,
    required this.name,
    required this.imageUrl,
    this.description,
    required this.pricePerHour,
    required this.openingTime,
    required this.closingTime,
    required this.workingDays,
    this.address,
    this.phone,
    this.isActive = true,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        imageUrl,
        description,
        pricePerHour,
        openingTime,
        closingTime,
        workingDays,
        address,
        phone,
        isActive,
      ];
}
