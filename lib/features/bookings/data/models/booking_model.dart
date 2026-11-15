import 'package:playzone/features/bookings/domain/entities/booking_entity.dart';

class BookingModel extends BookingEntity {
  const BookingModel({
    super.id,
    required super.fieldId,
    super.userId,
    required super.bookingDate,
    required super.startTime,
    required super.endTime,
    required super.price,
    required super.status,
    super.fieldName,
    super.bookingCode,
    required super.depositAmount,
    super.createdAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    String? name;

    if (json['field_name'] != null) {
      name = json['field_name'].toString();
    } else if (json['fields'] is Map && json['fields']['name'] != null) {
      name = json['fields']['name'].toString();
    }

    return BookingModel(
      id: json['id']?.toString(),
      fieldId: json['field_id'].toString(),
      userId: json['user_id']?.toString(),

      bookingDate: DateTime.parse(json['booking_date'].toString()),

      startTime: json['start_time'].toString(),
      endTime: json['end_time'].toString(),

      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      status: json['status']?.toString() ?? 'pending',
      fieldName: name,

      bookingCode: json['booking_code']?.toString(),

      depositAmount: (json['deposit_amount'] as num?)?.toDouble() ?? 0.0,

      // وقت إنشاء الحجز من قاعدة البيانات
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null && id!.isNotEmpty) 'id': id,

      'field_id': fieldId,
      'user_id': userId,

      'booking_date':
          '${bookingDate.year.toString().padLeft(4, '0')}-'
          '${bookingDate.month.toString().padLeft(2, '0')}-'
          '${bookingDate.day.toString().padLeft(2, '0')}',

      'start_time': startTime,
      'end_time': endTime,
      'price': price,
      'status': status,
      'deposit_amount': depositAmount,

      if (bookingCode != null && bookingCode!.isNotEmpty)
        'booking_code': bookingCode,
    };
  }
}
