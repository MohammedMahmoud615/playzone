import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:playzone/core/services/fcm_token_service.dart';
import 'package:playzone/core/theme/app_theme.dart';
import 'package:playzone/features/auth/presentation/blocs/bloc/login_bloc.dart';
import 'package:playzone/features/auth/presentation/pages/login_screen.dart';
import 'package:playzone/features/home/presentation/pages/main_screen.dart';
import 'package:playzone/features/onboarding/data/data_sources/onboarding_local_data_source.dart';
import 'package:playzone/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:playzone/firebase_options.dart';
import 'package:playzone/injection_container.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('ar', null);

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await Supabase.initialize(
    url: 'https://wvchncfsyhngctqdxjcn.supabase.co',
    // ignore: deprecated_member_use
    anonKey:
    'sb_publishable_72f7U03U4ylvSFvSFfnHKA_vXM0dtls'
  );

  await init();

  final fcmService = FcmService(
    supabase: Supabase.instance.client,
  );

  await fcmService.initialize();

  final hasSeenOnboarding =
      await OnboardingLocalDataSource().hasSeenOnboarding();

  runApp(
    MyApp(hasSeenOnboarding: hasSeenOnboarding),
  );
}

class MyApp extends StatelessWidget {
  final bool hasSeenOnboarding;

  const MyApp({
    super.key,
    required this.hasSeenOnboarding,
  });

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    final session = Supabase.instance.client.auth.currentSession;
    final isLoggedIn = session != null;

    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'PlayZone - Football Booking',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,

      home: !hasSeenOnboarding
          ? OnboardingPage(
              onFinished: () {
                final navigator = navigatorKey.currentState;

                if (navigator == null) {
                  return;
                }

                navigator.pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => isLoggedIn
                        ? const MainScreen()
                        : BlocProvider(
                            create: (_) => sl<LoginBloc>(),
                            child: const LoginScreen(),
                          ),
                  ),
                );
              },
            )
          : isLoggedIn
              ? const MainScreen()
              : BlocProvider(
                  create: (_) => sl<LoginBloc>(),
                  child: const LoginScreen(),
                ),
    );
  }
}
