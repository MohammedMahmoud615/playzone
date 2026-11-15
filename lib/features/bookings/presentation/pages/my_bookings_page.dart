
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:playzone/features/bookings/presentation/blocs/bloc/booking_bloc.dart';
import 'package:playzone/features/bookings/presentation/blocs/bloc/booking_event.dart';
import 'package:playzone/features/bookings/presentation/blocs/bloc/booking_state.dart';
import 'package:playzone/features/bookings/presentation/widgets/booking_card.dart';
import 'package:playzone/features/bookings/presentation/widgets/booking_select_bottom.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({super.key});

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {
  String states = 'pending';

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_onScroll);

    // تحميل الحجوزات عند فتح الصفحة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadBookings();
      }
    });
  }

  // جلب الحجوزات الأولى
  void _loadBookings() {
    final userId = Supabase.instance.client.auth.currentUser?.id;

    if (userId == null || userId.isEmpty) return;

    // العودة إلى بداية القائمة عند تغيير الحالة
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }

    context.read<BookingBloc>().add(
      GetUserBookingsEvent(
        userId: userId,
        state: states,
      ),
    );
  }

  // تحميل المزيد عند الاقتراب من نهاية القائمة
  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;

    if (position.pixels >= position.maxScrollExtent - 300) {
      final currentState = context.read<BookingBloc>().state;

      if (currentState is UserBookingsLoaded &&
          currentState.hasMore &&
          !currentState.isLoadingMore) {
        context.read<BookingBloc>().add(
          const LoadMoreUserBookingsEvent(),
        );
      }
    }
  }

  // تحديث الحجوزات بالسحب للأسفل
  Future<void> _refreshBookings() async {
    _loadBookings();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'حجوزاتي',
            style: theme.textTheme.titleLarge,
          ),
          elevation: 0,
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
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        'ملاعب كرة القدم',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(
                              color: Colors.grey,
                              fontSize: 10,
                            ),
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
                ],
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            // زر اختيار حالة الحجز
            Padding(
              padding: const EdgeInsets.all(16),
              child: BookingSelectBottom(
                initialState: states,
                select: (value) {
                  if (states == value) return;

                  setState(() {
                    states = value;
                  });

                  _loadBookings();
                },
              ),
            ),

            // محتوى الحجوزات
            Expanded(
              child: BlocBuilder<BookingBloc, BookingState>(
                builder: (context, state) {

                  // التحميل الأول
                  if (state is BookingLoading) {
                    return Center(
                      child: Lottie.asset(
                        'assets/animations/Lodinge.json',
                        width: 200,
                      ),
                    );
                  }

                  // الخطأ
                  if (state is BookingError) {
                    return Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Lottie.asset(
                              'assets/animations/404_error_page_with_cat.json',
                              width: 250,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              state.message,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton.icon(
                              onPressed: _loadBookings,
                              icon: const Icon(Icons.refresh),
                              label: const Text('إعادة المحاولة'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // الحجوزات
                  if (state is UserBookingsLoaded) {
                    final sortedBookings = [...state.bookings]
                      ..sort((a, b) {
                        final aDate = a.createdAt;
                        final bDate = b.createdAt;

                        if (aDate == null && bDate == null) {
                          return 0;
                        }

                        if (aDate == null) return 1;
                        if (bDate == null) return -1;

                        return bDate.compareTo(aDate);
                      });

                    return RefreshIndicator(
                      onRefresh: _refreshBookings,
                      child: sortedBookings.isEmpty
                          ? ListView(
                              controller: _scrollController,
                              physics:
                                  const AlwaysScrollableScrollPhysics(),
                              children: [
                                const SizedBox(height: 100),
                                SizedBox(
                                  height: 170,
                                  child: Lottie.asset(
                                    'assets/animations/not found.json',
                                    repeat: true,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                const SizedBox(height: 15),
                                const Center(
                                  child: Text(
                                    'لا توجد حجوزات حالياً',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : ListView.builder(
                              controller: _scrollController,
                              physics:
                                  const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),

                              // إضافة عنصر التحميل في نهاية القائمة
                              itemCount: sortedBookings.length +
                                  (state.hasMore ? 1 : 0),

                              itemBuilder: (context, index) {

                                // عرض الحجز
                                if (index < sortedBookings.length) {
                                  return BookingCard(
                                    booking: sortedBookings[index],
                                  );
                                }

                                // تحميل المزيد
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 20,
                                  ),
                                  child: Center(
                                    child: state.isLoadingMore
                                        ? const CircularProgressIndicator()
                                        : const Text(
                                            'اسحب للأسفل لتحميل المزيد',
                                            style: TextStyle(
                                              color: Colors.grey,
                                            ),
                                          ),
                                  ),
                                );
                              },
                            ),
                    );
                  }

                  // الحالة الابتدائية
                  return Center(
                    child: ElevatedButton.icon(
                      onPressed: _loadBookings,
                      icon: const Icon(Icons.refresh),
                      label: const Text('تحميل الحجوزات'),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }
}
