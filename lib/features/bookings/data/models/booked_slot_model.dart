class BookedSlotModel {
  final String startTime;
  final String endTime;

  const BookedSlotModel({
    required this.startTime,
    required this.endTime,
  });

  factory BookedSlotModel.fromJson(Map<String, dynamic> json) {
    return BookedSlotModel(
      startTime: json['start_time'].toString().substring(0, 5),
      endTime: json['end_time'].toString().substring(0, 5),
    );
  }
}
