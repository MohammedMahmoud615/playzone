
import 'package:custom_navigation_bar/custom_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:playzone/core/theme/app_colors.dart';
import 'package:playzone/features/bookings/presentation/blocs/bloc/booking_bloc.dart';
import 'package:playzone/features/bookings/presentation/blocs/bloc/booking_event.dart';
import 'package:playzone/features/bookings/presentation/pages/my_bookings_page.dart';
import 'package:playzone/features/home/presentation/pages/home_page.dart';
import 'package:playzone/features/notifications/presentation/blocs/bloc/notification_bloc.dart';
import 'package:playzone/features/notifications/presentation/blocs/bloc/notification_event.dart';
import 'package:playzone/features/profile/presentation/pages/profile_page.dart';
import 'package:playzone/injection_container.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MainScreen extends StatefulWidget {
  final int initialIndex;

  const MainScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late final NotificationBloc _notificationBloc;
  late final BookingBloc _bookingBloc;

  late int _currentIndex;

  int _bookingsPageKey = 0;

  @override
  void initState() {
    super.initState();

    _currentIndex = widget.initialIndex.clamp(0, 2);

    _bookingBloc = sl<BookingBloc>();

    _notificationBloc = sl<NotificationBloc>();

    // تحميل إشعارات المستخدم
    _notificationBloc.add(LoadNotifications());

    // تحميل الحجوزات إذا كانت صفحة الحجوزات هي الصفحة الأولى
    if (_currentIndex == 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _loadUserBookings();
        }
      });
    }
  }

  void _loadUserBookings() {
    final userId = Supabase.instance.client.auth.currentUser?.id;

    if (userId == null || userId.isEmpty) {
      return;
    }

    _bookingBloc.add(
      GetUserBookingsEvent(
        userId: userId,
        state: 'pending',
      ),
    );
  }

  void _onNavigationItemSelected(int index) {
    if (index < 0 || index > 2) return;

    if (_currentIndex == index) {
      if (index == 1) {
        setState(() {
          _bookingsPageKey++;
        });

        _loadUserBookings();
      }

      return;
    }

    setState(() {
      _currentIndex = index;

      if (index == 1) {
        _bookingsPageKey++;
      }
    });

    if (index == 1) {
      _loadUserBookings();
    }
  }

  @override
  void dispose() {
    // لا نغلق الـ Blocs هنا لأنها مُدارة بواسطة GetIt.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return MultiBlocProvider(
      providers: [
        BlocProvider<BookingBloc>.value(
          value: _bookingBloc,
        ),
        BlocProvider<NotificationBloc>.value(
          value: _notificationBloc,
        ),
      ],
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          extendBody: true,
          body: IndexedStack(
            index: _currentIndex,
            children: [
              const HomePage(),

              MyBookingsPage(
                key: ValueKey(_bookingsPageKey),
              ),

              const ProfilePage(),
            ],
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(
              12,
              0,
              12,
              10,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppColors.primary.withValues(
                    alpha: 0.35,
                  ),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black,
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                  BoxShadow(
                    color: AppColors.primary.withValues(
                      alpha: 0.5,
                    ),
                    blurRadius: 25,
                    spreadRadius: 0.5,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: CustomNavigationBar(
                  currentIndex: _currentIndex,
                  onTap: _onNavigationItemSelected,
                  backgroundColor: colorScheme.surface,
                  isFloating: false,
                  elevation: 0,
                  borderRadius: const Radius.circular(24),
                  bubbleCurve: Curves.easeOutBack,
                  scaleCurve: Curves.easeOutBack,
                  scaleFactor: 0.35,
                  iconSize: 22,
                  selectedColor: AppColors.primary,
                  unSelectedColor:
                      colorScheme.onSurface.withValues(
                    alpha: 0.48,
                  ),
                  strokeColor: AppColors.primary,
                  items: [
                    CustomNavigationBarItem(
                      icon: const FaIcon(
                          FontAwesomeIcons.house,
                      ),
                      selectedIcon:const  FaIcon(
                          FontAwesomeIcons.solidHouse,
                      ),
                      title: Text(
                        'الرئيسية',
                        style: textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    CustomNavigationBarItem(
                      icon: const FaIcon(
                        FontAwesomeIcons.calendarDays,
                      ),
                      selectedIcon: const FaIcon(
                        FontAwesomeIcons.solidCalendarDays,
                      ),
                      title: Text(
                        'حجوزاتي',
                        style: textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    CustomNavigationBarItem(
                      icon: const FaIcon(
                        FontAwesomeIcons.user,
                        
                      ),
                      selectedIcon: const FaIcon(
                        FontAwesomeIcons.solidUser,
                      ),
                      title: Text(
                        'حسابي',
                        style: textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
