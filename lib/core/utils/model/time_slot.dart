enum TimeSlotStatus {
  available,
  booked,
  blocked,
  past,
}

class TimeSlot {
  final String startTime;
  final String endTime;
  final String displayTime;
  final TimeSlotStatus status;

  const TimeSlot({
    required this.startTime,
    required this.endTime,
    required this.displayTime,
    required this.status,
  });

  bool get isAvailable => status == TimeSlotStatus.available;
  bool get isBooked => status == TimeSlotStatus.booked;
  bool get isBlocked => status == TimeSlotStatus.blocked;
  bool get isPast => status == TimeSlotStatus.past;
}