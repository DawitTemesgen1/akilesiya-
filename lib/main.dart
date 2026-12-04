import 'dart:async';
import 'dart:developer' as developer;

import 'package:amde_haymanot_abalat_guday/app/app.dart';
import 'package:amde_haymanot_abalat_guday/app/app_restart_wrapper.dart';
import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/network/api_service.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/language_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/profile_config_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/sync_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/tenant_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/user_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/activities/providers/activity_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/home/presentation/content_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

// Exported brand tokens & navigator key for backward compatibility across modules
const Color primaryColor = AppColors.primaryColor;
const Color accentColor = AppColors.accentColor;

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: 'assets/.env');

    final apiBaseUrl = _getApiBaseUrl();
    developer.log('🔌 API URL Configured: $apiBaseUrl', name: 'Main');

    ApiService.initialize(baseUrl: apiBaseUrl);
    await initializeDateFormatting('am', null);

    developer.log('✅ Application Initialized Successfully', name: 'Main');
  } catch (e, stackTrace) {
    developer.log('💥 App initialization failed: $e',
        name: 'Main', error: e, stackTrace: stackTrace);
    runApp(MaterialApp(home: _InitializationErrorScreen(error: e)));
    return;
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => TenantProvider()),
        ChangeNotifierProvider(create: (_) => ActivityProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => SyncProvider()),
        ChangeNotifierProvider(create: (_) => ContentManager()),
        ChangeNotifierProvider(create: (_) => ProfileConfigProvider()),
      ],
      child: AppRestartWrapper(
        child: AkilesiyaApp(navigatorKey: navigatorKey),
      ),
    ),
  );
}

String _getApiBaseUrl() {
  return 'https://akilesiya.amdehaymanot.com/api';
}

class _InitializationErrorScreen extends StatelessWidget {
  final Object error;
  const _InitializationErrorScreen({required this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline,
                  size: 64, color: AppColors.errorColor),
              const SizedBox(height: 20),
              const Text(
                'App Initialization Failed',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                'Error: $error',
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 14, color: AppColors.errorColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
