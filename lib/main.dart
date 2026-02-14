import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:triviax/core/theme/app_controller.dart';
import 'core/theme/app_theme.dart';
import 'features/home/view/home_screen.dart';
import 'features/quiz/view/quiz_screen.dart';
import 'features/result/view/result_screen.dart';
import 'features/admin/view/admin_screen.dart';

void main() {
  Get.put(ThemeController());

  runApp(
    const ProviderScope(
      child: TriviaXApp(),
    ),
  );
}

class TriviaXApp extends StatelessWidget {
  const TriviaXApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,

      theme: AppTheme.lightTheme.copyWith(
        textTheme: GoogleFonts.poppinsTextTheme(AppTheme.lightTheme.textTheme),
      ),
      darkTheme: AppTheme.darkTheme.copyWith(
        textTheme: GoogleFonts.poppinsTextTheme(AppTheme.darkTheme.textTheme),
      ),
      themeMode: ThemeMode.light,

      home: const HomeScreen(),

      routes: {
        "/quiz": (context) => const QuizScreen(),
        "/result": (context) => const ResultScreen(),
        "/admin": (context) => const AdminScreen(),
      },
    );
  }
}
