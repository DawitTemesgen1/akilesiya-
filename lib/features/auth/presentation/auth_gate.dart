import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/user_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/home/presentation/home_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/auth/presentation/start_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/auth/presentation/loading_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        // 1. While the provider is checking the initial auth state, show a loading screen.
        if (userProvider.isLoading) {
          return const LoadingScreen();
        }

        // 2. If done loading and the user is logged in, show the main app.
        if (userProvider.isLoggedIn) {
          return HomeScreen();
        }

        // 3. Otherwise, the user is logged out, so show the public start screen.
        return const StartScreen();
      },
    );
  }
}
