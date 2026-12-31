import 'dart:io';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/app_logger.dart';
import 'data/repositories/technician_repo.dart';
import 'firebase_options.dart';
import 'presentation/providers/directory_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  AppLogger.i('Firebase initialized');

  // Crashlytics setup for Closed Testing & Production stability
  FlutterError.onError = (details) {
    AppLogger.e('Flutter fatal error', details.exception, details.stack);
    FirebaseCrashlytics.instance.recordFlutterFatalError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.e('Platform dispatcher error', error, stack);
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  // Protects Firestore writes from bots without requiring user login
  await FirebaseAppCheck.instance.activate(
    androidProvider:
        kReleaseMode ? AndroidProvider.playIntegrity : AndroidProvider.debug,
  );
  AppLogger.i('Firebase App Check activated');

  final prefs = await SharedPreferences.getInstance();
  final repo = TechnicianRepository(prefs: prefs);

  runApp(
    MultiProvider(
      providers: [
        Provider<TechnicianRepository>.value(value: repo),
        ChangeNotifierProvider(
          create: (_) => DirectoryProvider(repo: repo, prefs: prefs),
        ),
      ],
      child: const RewaDirectoryApp(),
    ),
  );
}

class RewaDirectoryApp extends StatefulWidget {
  const RewaDirectoryApp({super.key});

  @override
  State<RewaDirectoryApp> createState() => _RewaDirectoryAppState();
}

class _RewaDirectoryAppState extends State<RewaDirectoryApp> {
  final _appRouter = AppRouter();

  @override
  void initState() {
    super.initState();
    _checkForPlayStoreUpdate();
  }

  Future<void> _checkForPlayStoreUpdate() async {
    if (!kReleaseMode || !Platform.isAndroid) return;
    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.updateAvailability == UpdateAvailability.updateAvailable) {
        await InAppUpdate.startFlexibleUpdate();
        await InAppUpdate.completeFlexibleUpdate();
      }
    } catch (_) {
      // Silently ignore when installed outside Google Play
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        context.select<DirectoryProvider, bool>((p) => p.isDarkMode);

    return ScreenUtilInit(
      designSize: const Size(360, 800),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, __) => GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: MaterialApp.router(
          title: 'Rewa Technicians',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
          routerConfig: _appRouter.config(),
        ),
      ),
    );
  }
}
