import 'package:flutter/material.dart';
import 'package:todo_application_with_routing/constants/app_colors.dart';
import 'package:todo_application_with_routing/view/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DSTP Todo',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.bgColor,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.fabColor,
          secondary: AppColors.activeCheckboxColor,
          surface: AppColors.bottomSheetBgColor,
        ),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
      ),
      home: const SplashScreen(),
    );
  }
}
