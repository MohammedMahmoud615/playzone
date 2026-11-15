import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:playzone/features/profile/presentation/widgets/delete_account_dialog.dart';
import 'package:playzone/features/profile/presentation/widgets/profile_delete_account_button.dart';
import 'package:playzone/features/profile/presentation/widgets/profile_identity_widget.dart';
import 'package:playzone/features/profile/presentation/widgets/profile_info_tile.dart';
import 'package:playzone/features/profile/presentation/widgets/profile_logout_button.dart';
import 'package:playzone/features/auth/presentation/blocs/bloc/login_bloc.dart';
import 'package:playzone/features/auth/presentation/pages/login_screen.dart';
import 'package:playzone/features/profile/presentation/widgets/profile_social_media_widget.dart';
import 'package:playzone/injection_container.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final metadata = user?.userMetadata ?? {};

    final fullName = metadata['full_name']?.toString() ?? 'مستخدم بلاي زون';

    final phone = metadata['phone']?.toString() ?? 'غير محدد';

    final email = user?.email ?? 'غير محدد';

    final theme = Theme.of(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text('الملف الشخصي', style: theme.textTheme.titleLarge),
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
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'ملاعب كرة القدم',
                        style: theme.textTheme.bodySmall?.copyWith(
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
                        color: theme.colorScheme.primary,
                        width: 1.5,
                      ),
                    ),
                    child: const CircleAvatar(
                      radius: 21,
                      backgroundImage: AssetImage('assets/images/images.png'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        body: SingleChildScrollView(
          padding: const EdgeInsets.only(left: 20,right: 20,bottom: 50),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // const SizedBox(height: 20),

              ProfileIdentityWidget(fullName: fullName),

              const SizedBox(height: 25),

              ProfileInfoTile(
                title: 'الاسم',
                value: fullName,
                icon: FontAwesomeIcons.user,
              ),
              const SizedBox(height: 10),

              if (phone.isNotEmpty && phone != 'غير محدد') ...[
                ProfileInfoTile(
                  title: 'رقم الهاتف',
                  value: phone,
                  icon: FontAwesomeIcons.phone,
                ),
                const SizedBox(height: 14),
              ],

              ProfileInfoTile(
                title: 'البريد الإلكتروني',
                value: email,
                icon: FontAwesomeIcons.envelope,
              ),
              const SizedBox(height: 15),

              SocialMediaWidget(),
              const SizedBox(height: 25),

              ProfileLogoutButton(
                onPressed: () async {
                  final confirmed = await showConfirmBottomSheet(
                    context: context,
                    title: 'تسجيل الخروج؟',
                    message: 'هل أنت متأكد أنك تريد تسجيل الخروج من حسابك؟',
                    confirmText: 'تسجيل الخروج',
                    confirmColor: Theme.of(context).colorScheme.primary,
                  );

                  if (!context.mounted || !confirmed) return;

                  try {
                    await Supabase.instance.client.auth.signOut();

                    if (!context.mounted) return;

                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (_) => BlocProvider<LoginBloc>(
                          create: (_) => sl<LoginBloc>(),
                          child: const LoginScreen(),
                        ),
                      ),
                      (route) => false,
                    );
                  } catch (e) {
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تعذر تسجيل الخروج، حاول مرة أخرى'),
                      ),
                    );
                  }
                },
              ),

              const SizedBox(height: 14),

              ProfileDeleteAccountButton(
                onPressed: () async {
                  final confirmed = await showConfirmBottomSheet(
                    context: context,
                    title: 'حذف الحساب نهائياً؟',
                    message:
                        'هل أنت متأكد من رغبتك في حذف حسابك؟ '
                        'سيتم حذف بياناتك الشخصية مع الاحتفاظ '
                        'بسجلات الحجوزات التاريخية اللازمة للنظام. '
                        'يمكنك التواصل مع الدعم خلال فترة الانتظار '
                        'البالغة 30 يوماً.',
                    confirmText: 'حذف الحساب',
                    confirmColor: Colors.redAccent,
                  );

                  if (!context.mounted || !confirmed) return;

                  try {
                    // 1. إنشاء طلب الحذف في قاعدة البيانات
                    await Supabase.instance.client.rpc(
                      'request_account_deletion',
                    );

                    // 2. استدعاء Edge Function لحظر الحساب
                    final response = await Supabase.instance.client.functions
                        .invoke('enforce-account-deletion');

                    final data = response.data;

                    if (response.status != 200 ||
                        data is! Map ||
                        data['success'] != true) {
                      throw Exception('تعذر إيقاف الحساب');
                    }

                    // 3. تسجيل الخروج
                    await Supabase.instance.client.auth.signOut();
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (_) => BlocProvider<LoginBloc>(
                          create: (_) => sl<LoginBloc>(),
                          child: const LoginScreen(),
                        ),
                      ),
                      (route) => false,
                    );

                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'تم استلام طلب حذف حسابك. سيتم تنفيذ الحذف بعد 30 يوماً.',
                        ),
                      ),
                    );

                    // TODO: الانتقال إلى شاشة تسجيل الدخول
                  } catch (e) {
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'تعذر تقديم طلب حذف الحساب. حاول مرة أخرى.',
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 50)

            ],
          ),
        ),
      ),
    );
  }
}
