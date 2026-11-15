import 'package:flutter/material.dart';
import 'package:playzone/features/bookings/domain/entities/booked_slot_entity.dart';
import 'package:playzone/core/utils/working_days_helper.dart';

class TimeSlot {
  final String startTime;
  final String endTime;
  final String displayTime;
  final bool isBooked;
  final bool isPast;

  const TimeSlot({
    required this.startTime,
    required this.endTime,
    required this.displayTime,
    this.isBooked = false,
    this.isPast = false,
  });

  // الفترة متاحة إذا لم تكن محجوزة ولم يفت وقتها.
  bool get isAvailable => !isBooked && !isPast;

  // إنشاء نسخة مع تعديل الخصائص المطلوبة فقط.
  TimeSlot copyWith({
    String? startTime,
    String? endTime,
    String? displayTime,
    bool? isBooked,
    bool? isPast,
  }) {
    return TimeSlot(
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      displayTime: displayTime ?? this.displayTime,
      isBooked: isBooked ?? this.isBooked,
      isPast: isPast ?? this.isPast,
    );
  }
}

class SlotGenerator {
  // تحويل الوقت إلى دقائق منذ منتصف الليل.
  // أمثلة: 06:00 = 360، و02:00 PM = 840.
  static int timeToMinutes(String timeStr) {
    final value = timeStr.trim().toUpperCase();

    // دعم 6:00 AM و 2:00 PM.
    final amPmMatch = RegExp(
      r'^(\d{1,2}):(\d{2})(?::\d{2})?\s*(AM|PM)$',
    ).firstMatch(value);

    if (amPmMatch != null) {
      var hour = int.parse(amPmMatch.group(1)!);
      final minute = int.parse(amPmMatch.group(2)!);
      final period = amPmMatch.group(3)!;

      if (hour < 1 || hour > 12 || minute > 59) {
        return -1;
      }

      if (period == 'AM') {
        if (hour == 12) hour = 0;
      } else {
        if (hour != 12) hour += 12;
      }

      return hour * 60 + minute;
    }

    // دعم 06:00 و06:00:00.
    final match = RegExp(
      r'^(\d{1,2}):(\d{2})(?::\d{2}(?:\.\d+)?)?$',
    ).firstMatch(value);

    if (match == null) return -1;

    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);

    if (hour > 23 || minute > 59) {
      return -1;
    }

    return hour * 60 + minute;
  }

  // تحويل الدقائق إلى وقت بنظام 24 ساعة.
  static String minutesToTime24(int totalMinutes) {
    final hour = (totalMinutes ~/ 60) % 24;
    final minute = totalMinutes % 60;

    return '${hour.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')}';
  }

  // تحويل الدقائق إلى وقت بنظام 12 ساعة.
  static String minutesToTime12(int totalMinutes) {
    final hour24 = (totalMinutes ~/ 60) % 24;
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minute = totalMinutes % 60;

    return '${hour12.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')}';
  }

  // تحديد الفترة الزمنية باللغة العربية.
  static String getArabicPeriod(int totalMinutes) {
    final hour = (totalMinutes ~/ 60) % 24;

    if (hour < 6) return 'فجرًا';
    if (hour < 12) return 'صباحًا';
    if (hour < 17) return 'ظهرًا';
    if (hour < 20) return 'عصرًا';

    return 'مساءً';
  }

  // تنسيق الوقت الذي يظهر للمستخدم.
  static String formatSlotTime({
    required int startMinutes,
    required int endMinutes,
  }) {
    final start = minutesToTime12(startMinutes);
    final end = minutesToTime12(endMinutes);
    final period = getArabicPeriod(startMinutes);

    return '$start - $end : $period';
  }

  // إنشاء فترات الحجز للملعب في التاريخ المختار.
  static List<TimeSlot> generateSlots({
    required String openingTime,
    required String closingTime,
    required DateTime selectedDate,
    required List<BookedSlotEntity> bookedSlots,
    required List<int> workingDays,
  }) {
    final opening = timeToMinutes(openingTime);
    var closing = timeToMinutes(closingTime);

    // التحقق من صحة الأوقات.
    if (opening < 0 || closing < 0) {
      return [];
    }

    // التحقق من أن الملعب يعمل في اليوم المختار.
    final isWorking = WorkingDaysHelper.isFieldWorkingOnDate(
      workingDays,
      selectedDate,
    );

    if (!isWorking) {
      return [];
    }

    // إذا كان الإغلاق بعد منتصف الليل.
    if (closing <= opening) {
      closing += 24 * 60;
    }

    final now = DateTime.now();
    final isToday = DateUtils.isSameDay(selectedDate, now);
    final isBeforeToday = DateUtils.dateOnly(selectedDate)
        .isBefore(DateUtils.dateOnly(now));

    final currentMinutes = now.hour * 60 + now.minute;
    final slots = <TimeSlot>[];

    // إنشاء فترة جديدة كل 60 دقيقة.
    for (
      var start = opening;
      start + 60 <= closing;
      start += 60
    ) {
      final end = start + 60;

      // إبقاء الفترات الماضية ظاهرة، مع منع حجزها.
      final isPast = isBeforeToday ||
    (isToday && start <= currentMinutes);

if (isPast) {
  continue;
}

      // فحص تداخل الفترة مع الحجوزات الموجودة.
      final isBooked = bookedSlots.any((booking) {
        final bookingStart = timeToMinutes(booking.startTime);
        final bookingEnd = timeToMinutes(booking.endTime);

        if (bookingStart < 0 || bookingEnd < 0) {
          return false;
        }

        return bookingStart < end && bookingEnd > start;
      });

      slots.add(
        TimeSlot(
          startTime: minutesToTime24(start),
          endTime: minutesToTime24(end),
          displayTime: formatSlotTime(
            startMinutes: start,
            endMinutes: end,
          ),
          isBooked: isBooked,
          isPast: isPast,
        ),
      );
    }

    return slots;
  }
}