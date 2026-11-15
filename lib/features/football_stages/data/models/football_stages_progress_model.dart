
import '../../domain/entities/football_stages_progress_entity.dart';

class FootballStagesProgressModel extends FootballStagesProgressEntity {
  const FootballStagesProgressModel({
    required super.totalConfirmedBookings,
    required super.availableRewardCount,
    required super.redeemedRewardCount,
  });

  factory FootballStagesProgressModel.fromData({
    required Map<String, dynamic>? progressRow,
    required List<Map<String, dynamic>> rewardRows,
  }) {
    final rawCount = progressRow?['total_confirmed_bookings'];

    final totalCount = rawCount is num
        ? rawCount.toInt()
        : int.tryParse('$rawCount') ?? 0;

    final availableCount = rewardRows.where((row) {
      return row['status'] == 'available';
    }).length;

    final redeemedCount = rewardRows.where((row) {
      return row['status'] == 'redeemed';
    }).length;

    return FootballStagesProgressModel(
      totalConfirmedBookings: totalCount,
      availableRewardCount: availableCount,
      redeemedRewardCount: redeemedCount,
    );
  }
}
