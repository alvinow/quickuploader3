import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/files/providers/file_provider.dart';
import 'features/upload/providers/upload_provider.dart';
import 'features/sharing/providers/access_control_provider.dart';
import 'features/sharing/providers/sharing_provider.dart';
import 'features/storage/providers/storage_provider.dart';
import 'features/admin/providers/admin_provider.dart';
import 'features/sharing/services/sharing_service.dart';
import 'features/sharing/services/access_control_service.dart';
import 'features/admin/services/admin_service.dart';
import 'core/network/dio_client.dart';
import 'core/i18n/localization_provider.dart';
import 'features/auth/screens/login_screen.dart';
import 'screens/drive_dashboard_screen.dart';
import 'screens/admin_dashboard_screen.dart';
import 'core/config/app_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load configuration before starting the app
  await AppConfig.initialize();
  
  runApp(const MyApp()); 
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocalizationProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => FileProvider()),
        ChangeNotifierProvider(create: (_) => UploadProvider()),
        ChangeNotifierProvider(create: (_) => StorageProvider()),
        ChangeNotifierProvider(
          create: (_) => AccessControlProvider(
            AccessControlService(DioClient.instance)
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => SharingProvider(
            SharingService(DioClient.instance)
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => AdminProvider(
            AdminService(DioClient.instance)
          ),
        ),
      ],
      child: Consumer<LocalizationProvider>(
        builder: (context, localization, child) {
          // Wait for localization to be ready or use defaults
          if (localization.isLoading && localization.availableLanguages.isEmpty) {
            return MaterialApp(
              title: 'QuickUploader',
              home: const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              ),
            );
          }

          return MaterialApp(
            title: 'QuickUploader',
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: localization.availableLanguages.isNotEmpty
              ? localization.availableLanguages.map((lang) =>
                  Locale(lang.code.split('-').first, lang.code.contains('-') ? lang.code.split('-').last : null)
                ).toList()
              : [
                  const Locale('en', null),
                  const Locale('es', null),
                  const Locale('fr', null),
                  const Locale('de', null),
                  const Locale('id', null),
                ],
            locale: Locale(
              localization.currentLanguage.split('-').first,
              localization.currentLanguage.contains('-') ? localization.currentLanguage.split('-').last : null
            ),
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Color(int.parse(AppConfig.instance.primaryColor.replaceFirst('#', '0xFF'))),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          cardTheme: CardTheme(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          appBarTheme: const AppBarTheme(
            centerTitle: false,
            elevation: 0,
            scrolledUnderElevation: 1,
          ),
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2563EB),
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
          cardTheme: CardTheme(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          appBarTheme: const AppBarTheme(
            centerTitle: false,
            elevation: 0,
            scrolledUnderElevation: 1,
          ),
        ),
        builder: (context, child) => ResponsiveBreakpoints.builder(
          child: child!,
          breakpoints: [
            const Breakpoint(start: 0, end: 768, name: MOBILE),
            const Breakpoint(start: 769, end: 1024, name: TABLET),
            const Breakpoint(start: 1025, end: 1920, name: DESKTOP),
            const Breakpoint(start: 1921, end: double.infinity, name: '4K'),
          ],
        ),
            routes: {
              '/login': (context) => const LoginScreen(),
              '/dashboard': (context) => const DriveDashboardScreen(),
              '/admin': (context) => const AdminDashboardScreen(),
            },
            home: const AuthWrapper(),
          );
        },
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (authProvider.isLoading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (authProvider.isAuthenticated) {
          return const DriveDashboardScreen();
        }

        return const LoginScreen();
      },
    );
  }
}
