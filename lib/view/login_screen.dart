import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_application_with_routing/constants/app_colors.dart';
import 'package:todo_application_with_routing/constants/app_constants.dart';
import 'package:todo_application_with_routing/data/user_data.dart';
import 'package:todo_application_with_routing/model/user_model.dart';
import 'home_page_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  FocusNode emailFocus = FocusNode();
  FocusNode passFocus = FocusNode();
  bool isProtected = false;
  User? loggedInUser;
  bool isLoading = false;
  bool isChecked = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,

      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topRight,
            colors: [
              AppColors.appbarColor.withValues(alpha: 0.87),
              AppColors.bgColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.task_alt,
                      color: AppColors.fabColor,
                      size: 52,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "DSTP-Todo",
                      style: TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 44,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  "Welcome Back",
                  style: TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 38,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Sign in to continue your journey",
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.secondaryText, fontSize: 18),
              ),
              Container(
                margin: const EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 32,
                  bottom: 16,
                ),
                decoration: BoxDecoration(
                  boxShadow: emailFocus.hasFocus
                      ? [
                          const BoxShadow(
                            color: AppColors.appbarColor,
                            blurRadius: 6,
                            spreadRadius: 0.4,
                          ),
                        ]
                      : [],
                ),
                child: TextField(
                  focusNode: emailFocus,
                  autofillHints: const [AutofillHints.email],
                  controller: emailController,
                  style: const TextStyle(color: AppColors.primaryText),
                  onTap: () {
                    setState(() {});
                  },
                  onTapOutside: (event) {
                    emailFocus.unfocus();
                    setState(() {});
                  },
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.mail_outline),
                    prefixIconColor: AppColors.inputHintTextColor,
                    fillColor: AppColors.inputFieldBgColor,
                    filled: true,
                    hint: Text(
                      "Email Address",
                      style: TextStyle(color: AppColors.inputHintTextColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: AppColors.taskCardBorderColor.withValues(
                          alpha: 0.7,
                        ),
                        width: 1.0,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppColors.taskCardBorderColor,
                        width: 2.0,
                      ),
                    ),
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),

              Container(
                margin: const EdgeInsets.only(
                  left: 20,
                  right: 20,
                  bottom: 8,
                ),
                decoration: BoxDecoration(
                  boxShadow: passFocus.hasFocus
                      ? [
                          const BoxShadow(
                            color: AppColors.appbarColor,
                            blurRadius: 6,
                            spreadRadius: 0.4,
                          ),
                        ]
                      : [],
                ),
                child: TextField(
                  focusNode: passFocus,
                  obscureText: isProtected,
                  autofillHints: const [AutofillHints.password],
                  controller: passwordController,
                  style: const TextStyle(color: AppColors.primaryText),
                  onTap: () {
                    setState(() {});
                  },
                  onTapOutside: (event) {
                    passFocus.unfocus();
                    setState(() {});
                  },
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    fillColor: AppColors.inputFieldBgColor,
                    filled: true,
                    prefixIcon: Icon(Icons.lock_outline_rounded),
                    prefixIconColor: AppColors.inputHintTextColor,
                    suffixIcon: IconButton(
                      onPressed: () {
                        isProtected = !isProtected;
                        setState(() {});
                      },
                      icon: isProtected
                          ? Icon(Icons.visibility_off_outlined)
                          : Icon(Icons.visibility_outlined),
                    ),
                    hint: Text(
                      "Password",
                      style: TextStyle(color: AppColors.inputHintTextColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: AppColors.taskCardBorderColor.withValues(
                          alpha: 0.7,
                        ),
                        width: 1.0,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppColors.taskCardBorderColor,
                        width: 2.0,
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: CheckboxListTile(
                      controlAffinity: .leading,
                      value: isChecked,
                      onChanged: (value) {
                        isChecked = value!;
                        setState(() {});
                      },
                      title: Text(
                        "Remember Me",
                        style: TextStyle(color: AppColors.appbarColor),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      "Forget Password?",
                      style: TextStyle(color: AppColors.primaryBtnColor),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.appbarColor.withValues(
                      alpha: 0.7,
                    ),
                  ),

                  onPressed: () async {
                    setState(() {
                      isLoading = true;
                    });

                    for (var user in users) {
                      if (user.email == emailController.text &&
                          user.password == passwordController.text) {
                        loggedInUser = user;
                        break;
                      }
                    }

                    if (loggedInUser != null) {
                      final SharedPreferences prefs =
                          await SharedPreferences.getInstance();

                      await prefs.setBool(
                        AppConstants.remember_me_flag,
                        isChecked,
                      );
                      if (isChecked) {
                        await prefs.setString(
                          AppConstants.remember_me_email,
                          loggedInUser!.email,
                        );
                      }

                      // ignore: use_build_context_synchronously
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            "Welcome, ${loggedInUser!.name}",
                            style: GoogleFonts.acme(fontSize: 17),
                          ),
                          backgroundColor: Colors.green,
                        ),
                      );
                      Navigator.pushReplacement(
                        // ignore: use_build_context_synchronously
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              HomePageScreen(user: loggedInUser!),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            "Invalid email or password",
                            style: GoogleFonts.acme(fontSize: 17),
                          ),
                          backgroundColor: AppColors.cancelIconColor,
                        ),
                      );
                    }
                    setState(() {
                      isLoading = false;
                    });
                  },
                  child: isLoading
                      ? CircularProgressIndicator(color: AppColors.primaryText)
                      : Text(
                          "Login",
                          style: GoogleFonts.acme(
                            color: AppColors.primaryText,
                            fontSize: 20,
                          ),
                        ),
                ),
              ),
              SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Don't have an account?",
                    style: TextStyle(color: AppColors.primaryText),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      "Sign UP",
                      style: TextStyle(color: AppColors.primaryBtnColor),
                    ),
                  ),
                ],
              ),
            ],
          ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
