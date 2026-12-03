import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/api_key_screen.dart';
import 'screens/home_screen.dart';
import 'services/key_service.dart';
import 'services/language_provider.dart';
import 'services/model_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([initLanguage(), KeyService.init(), initAiModel()]);
  runApp(const CropDoctorApp());
}

class CropDoctorApp extends StatelessWidget {
  const CropDoctorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: appLang,
      builder: (_, lang, __) => MaterialApp(
        // No ValueKey here: remounting MaterialApp on language change wipes the
        // navigation stack (bounces pushed screens back to home). Screens with
        // a language picker (home, onboarding) rebuild reactively instead.
        title: 'Sasya AI',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          primaryColor: const Color(0xFF2D6A4F),
          scaffoldBackgroundColor: const Color(0xFF10211A),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF40916C),
            brightness: Brightness.dark,
          ),
          textTheme: GoogleFonts.merriweatherTextTheme(
            ThemeData.dark().textTheme,
          ),
          // Consistent button shape/padding app-wide (per-button colors still
          // override these where set inline).
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF1B4332),
            foregroundColor: Color(0xFFB7E4C7),
            elevation: 0,
            centerTitle: false,
          ),
        ),
        builder: (context, child) {
          final clamped = MediaQuery.of(context).copyWith(
            textScaler: MediaQuery.of(context).textScaler.clamp(
                  minScaleFactor: 1.0,
                  maxScaleFactor: 1.2,
                ),
          );
          return MediaQuery(data: clamped, child: child!);
        },
        home: KeyService.hasKey ? const HomeScreen() : const ApiKeyScreen(),
      ),
    );
  }
}
