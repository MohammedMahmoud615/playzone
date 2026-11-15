import 'package:equatable/equatable.dart';

class FootballStagesProgressEntity extends Equatable {
  const FootballStagesProgressEntity({
    required this.totalConfirmedBookings,
    required this.availableRewardCount,
    required this.redeemedRewardCount,
  });

  final int totalConfirmedBookings;
  final int availableRewardCount;
  final int redeemedRewardCount;

  @override
  // TODO: implement props
  List<Object?> get props => [
    totalConfirmedBookings,
    availableRewardCount,
    redeemedRewardCount,
  ];
}
