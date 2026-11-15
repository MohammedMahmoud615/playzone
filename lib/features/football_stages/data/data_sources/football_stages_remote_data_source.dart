
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/football_stages_progress_model.dart';

abstract class FootballStagesRemoteDataSource {
  Future<FootballStagesProgressModel> loadProgress(String userId);
}

class FootballStagesRemoteDataSourceImpl
    implements FootballStagesRemoteDataSource {
  final SupabaseClient supabase;

  FootballStagesRemoteDataSourceImpl({
    required this.supabase,
  });

  @override
  Future<FootballStagesProgressModel> loadProgress(
    String userId,
  ) async {
    final results = await Future.wait<dynamic>([
      supabase
          .from('booking_progress')
          .select('total_confirmed_bookings')
          .eq('user_id', userId)
          .maybeSingle(),
      supabase
          .from('booking_rewards')
          .select('status')
          .eq('user_id', userId)
          .eq('reward_type', 'free_hour'),
    ]);

    final progressRow = results[0] as Map<String, dynamic>?;

    final rewardRows = (results[1] as List)
        .map((row) => Map<String, dynamic>.from(row as Map))
        .toList();

    return FootballStagesProgressModel.fromData(
      progressRow: progressRow,
      rewardRows: rewardRows,
    );
  }
}
