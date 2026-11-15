import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:playzone/features/football_stages/presentation/blocs/bloc/football_stages_bloc.dart';
import 'package:playzone/features/football_stages/presentation/blocs/bloc/football_stages_event.dart';

import 'package:playzone/features/home/presentation/blocs/bloc/field_bloc.dart';
import 'package:playzone/features/home/presentation/widgets/featured_fields_section.dart';
import 'package:playzone/features/home/presentation/widgets/loyalty_points_card.dart';
import 'package:playzone/features/home/presentation/widgets/welcome_section.dart';

import 'package:playzone/features/notifications/presentation/blocs/bloc/notification_bloc.dart';
import 'package:playzone/features/notifications/presentation/blocs/bloc/notification_event.dart';
import 'package:playzone/features/notifications/presentation/blocs/bloc/notification_state.dart';
import 'package:playzone/features/notifications/presentation/pages/notifications_screen.dart';

import 'package:playzone/injection_container.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => sl<FieldBloc>()..add(FieldGetAllEvent())),

          BlocProvider(
            create: (_) => sl<NotificationBloc>()..add(LoadNotifications()),
          ),

          BlocProvider(
            create: (_) {
              final userId = Supabase.instance.client.auth.currentUser?.id;

              return sl<FootballStagesBloc>()
                ..add(LoadFootballStagesProgress(userId));
            },
          ),
        ],
        child: Builder(
          builder: (context) {
            return Scaffold(
              appBar: AppBar(
                title: Text(
                  'الرئيسية',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 16),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'كلاسيكو',
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              'ملاعب كرة القدم',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: Colors.grey, fontSize: 10),
                            ),
                          ],
                        ),

                        const SizedBox(width: 10),

                        Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Theme.of(context).colorScheme.primary,
                              width: 1.5,
                            ),
                          ),
                          child: const CircleAvatar(
                            radius: 21,
                            backgroundImage: AssetImage(
                              'assets/images/images.png',
                            ),
                          ),
                        ),

                        BlocBuilder<NotificationBloc, NotificationState>(
                          builder: (context, state) {
                            return IconButton(
                              onPressed: () {
                                final notificationBloc = context
                                    .read<NotificationBloc>();

                                notificationBloc.add(LoadNotifications());

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) {
                                      return BlocProvider.value(
                                        value: notificationBloc,
                                        child: const NotificationsScreen(),
                                      );
                                    },
                                  ),
                                );
                              },
                              icon: Badge(
                                isLabelVisible: state.unreadCount > 0,
                                backgroundColor: Colors.red,
                                smallSize: 10,
                                child: const Icon(
                                  Icons.notifications_outlined,
                                  size: 27,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              body: RefreshIndicator(
                onRefresh: () async {
                  final fieldBloc = context.read<FieldBloc>();
                  final footballStagesBloc = context.read<FootballStagesBloc>();

                  final refreshFuture = fieldBloc.stream.firstWhere(
                    (state) => state is FieldLoaded || state is FieldError,
                  );

                  fieldBloc.add(FieldGetAllEvent());

                  footballStagesBloc.add(RefreshFootballStagesProgress());

                  await refreshFuture;
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const WelcomeSection(),

                      const LoyaltyPointsCard(),

                        const Padding(
                          padding: EdgeInsets.only(
                            bottom: 50,
                            top: 5,
                            left: 10,
                            right: 10,
                          ),
                          child: FeaturedFieldsSection(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
