// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_application_with_routing/constants/app_colors.dart';
import 'package:todo_application_with_routing/constants/app_constants.dart';
import 'package:todo_application_with_routing/data/user_data.dart';
import 'package:todo_application_with_routing/model/user_model.dart';
import 'package:todo_application_with_routing/view/home_page_screen.dart';
import 'package:todo_application_with_routing/view/login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    checkUser();
  }

  Future<void> checkUser() async {
    await Future.delayed(const Duration(seconds: 2));
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    final rememberMe = prefs.getBool(AppConstants.remember_me_flag) ?? false;
    final rememberedEmail = prefs.getString(AppConstants.remember_me_email);

    // Find the remembered user (if any) first, then navigate exactly once.
    User? rememberedUser;
    if (rememberMe) {
      for (final user in users) {
        if (user.email == rememberedEmail) {
          rememberedUser = user;
          break;
        }
      }
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => rememberedUser != null
            ? HomePageScreen(user: rememberedUser)
            : const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topRight,
            radius: 1.3,
            colors: [
              AppColors.appbarColor.withValues(alpha: 0.87),
              AppColors.bgColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.taskCardBgColor,
                      border: Border.all(color: AppColors.taskCardBorderColor, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.appbarColor.withValues(alpha: 0.6),
                          blurRadius: 40,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.task_alt, color: AppColors.fabColor, size: 64),
                  ),
                  const SizedBox(height: 24),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      "DSTP-Todo",
                      style: GoogleFonts.acme(color: AppColors.primaryText, fontSize: 38),
                    ),
                  ),
                  const SizedBox(height: 32),
                  const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(color: AppColors.fabColor, strokeWidth: 3),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
