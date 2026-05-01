import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' as intl;

import 'package:easy_localization/easy_localization.dart';
import 'dart:ui' as ui;

import 'firebase_options.dart';
import 'core/navigation/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/navigation/routes.dart';

// Repositories
import 'core/repositories/auth_repository.dart';
import 'features/doctor/data/repositories/doctor_repository.dart';
import 'features/appointment/data/repositories/appointment_repository.dart';
import 'features/chat/data/repositories/chat_repository.dart';
import 'repositories/storage_repository.dart';

// Services
import 'services/profile_service.dart';
import 'core/utils/seed_data.dart';

// Cubits
import 'core/cubits/auth/auth_cubit.dart';
import 'core/cubits/auth/auth_state.dart';
import 'package:tele_care/features/doctor/presentation/cubit/doctor_cubit.dart';
import 'package:tele_care/features/appointment/presentation/cubit/appointment_cubit.dart';
import 'package:tele_care/features/patient/presentation/cubit/profile_cubit.dart';
import 'package:tele_care/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:tele_care/cubits/theme_cubit/theme_cubit.dart';
import 'package:tele_care/cubits/theme_cubit/theme_state.dart';
import 'package:tele_care/cubits/language_cubit/language_cubit.dart';
import 'package:tele_care/cubits/language_cubit/language_state.dart';


import 'features/patient/presentation/screens/patient_home_screen.dart';
import 'features/doctor/presentation/screens/doctor_dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Seed Initial Data (Firestore specialties and invitation codes)
  await SeedService.seedInitialData();

  // Initialize Firebase (AppCheck disabled for initial seed)
  
  // Initialize App Check (Temporarily disabled to ensure seeding works)
  /*
  await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.debug,
    appleProvider: AppleProvider.debug,
  );
  */
  
  // Initialize Localization
  await EasyLocalization.ensureInitialized();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: const Locale('en'),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Repositories
        Provider(create: (_) => AuthRepository()),
        Provider(create: (_) => DoctorRepository()),
        Provider(create: (_) => AppointmentRepository()),
        Provider(create: (_) => ProfileService()),
        Provider(create: (_) => ChatRepository()),
        Provider(create: (_) => StorageRepository()),

        // Cubits
        BlocProvider(
          create: (context) => AuthCubit(context.read<AuthRepository>()),
        ),
        BlocProvider(
          create: (context) => DoctorCubit(context.read<DoctorRepository>()),
        ),
        BlocProvider(
          create: (context) => AppointmentCubit(appointmentRepository: context.read<AppointmentRepository>()),
        ),
        BlocProvider(
          create: (context) => ProfileCubit(context.read<ProfileService>()),
        ),
        BlocProvider(
          create: (context) => ChatCubit(
            context.read<ChatRepository>(),
            context.read<StorageRepository>(),
          ),
        ),
        BlocProvider(
          create: (context) => ThemeCubit(),
        ),
        BlocProvider(
          create: (context) => LanguageCubit(),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          return BlocBuilder<LanguageCubit, LanguageState>(
            builder: (context, languageState) {
              return MaterialApp(
                title: 'Tele Care',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: themeState.themeMode,
                // RTL support and Localization
                locale: context.locale,
                localizationsDelegates: context.localizationDelegates,
                supportedLocales: context.supportedLocales,
                builder: (context, child) {
                  // Initialize intl default locale
                  intl.Intl.defaultLocale = context.locale.languageCode == 'ar' ? 'ar_EG' : 'en_US';
                  
                  return BlocListener<AuthCubit, AuthState>(
                    listener: (context, state) {
                      if (state is AuthUnauthenticated) {
                        AppRouter.navigatorKey.currentState?.pushNamedAndRemoveUntil(
                          AppRoutes.roleSelection, 
                          (route) => false,
                        );
                      }
                    },
                    child: Directionality(
                      textDirection: context.locale.languageCode == 'ar' ? ui.TextDirection.rtl : ui.TextDirection.ltr,
                      child: child!,
                    ),
                  );
                },
                // Navigation Setup
                navigatorKey: AppRouter.navigatorKey,
                initialRoute: AppRoutes.splash,
                onGenerateRoute: AppRouter.onGenerateRoute,
              );
            },
          );
        },
      ),
    );
  }
}

