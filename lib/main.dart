import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'theme/app_colors.dart';
import 'screens/login_screen.dart';
// import 'screens/main_layout.dart'; // removed unused import
import 'repositories/auth_repository.dart';
import 'core/storage/secure_storage_service.dart';
import 'core/network/api_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Check auth status
  final authRepo = AuthRepository(SecureStorageService(), ApiService());
  final isLoggedIn = await authRepo.checkAuthStatus();
  
  runApp(GPMSApp(isLoggedIn: isLoggedIn));
}

class GPMSApp extends StatelessWidget {
  final bool isLoggedIn;
  
  const GPMSApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => ()), // Placeholder
      ],
      child: MaterialApp(
        title: 'نظام إدارة مشاريع التخرج',
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('ar', 'SA'),
        ],
        locale: const Locale('ar', 'SA'),
        theme: ThemeData(
          primaryColor: AppColors.primary,
          scaffoldBackgroundColor: Colors.white,
          textTheme: GoogleFonts.cairoTextTheme(Theme.of(context).textTheme).apply(
            bodyColor: AppColors.textPrimary,
            displayColor: AppColors.textPrimary,
          ),
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            primary: AppColors.primary,
          ),
          useMaterial3: true,
        ),
        home: const LoginScreen(), // forced for testing
      ),
    );
  }
}
