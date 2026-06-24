import 'package:calorie_tracker/constants/color_constants.dart';
import 'package:calorie_tracker/services/auth_state_provider.dart';
import 'package:calorie_tracker/UI/auth/login_page.dart';
import 'package:calorie_tracker/UI/home_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthStateProvider>();

    if (authState.isLoading) {
      return Scaffold(
        backgroundColor: mainColor,
        body: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(activeElements),
          ),
        ),
      );
    }

    if (authState.isAuthenticated) {
      return const HomePage();
    }

    return const LoginPage();
  }
}
