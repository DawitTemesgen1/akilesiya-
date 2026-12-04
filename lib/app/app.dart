import 'package:amde_haymanot_abalat_guday/app/app_router.dart';
import 'package:amde_haymanot_abalat_guday/app/app_theme_builder.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/language_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/user_provider.dart';
import 'package:amde_haymanot_abalat_guday/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class AkilesiyaApp extends StatefulWidget {
  final GlobalKey<NavigatorState> navigatorKey;

  const AkilesiyaApp({super.key, required this.navigatorKey});

  @override
  State<AkilesiyaApp> createState() => _AkilesiyaAppState();
}

class _AkilesiyaAppState extends State<AkilesiyaApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    final userProvider = context.read<UserProvider>();
    _router = AppRouter.create(
      navigatorKey: widget.navigatorKey,
      userProvider: userProvider,
    );
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = context.watch<LanguageProvider>();
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp.router(
      themeMode: themeProvider.themeMode,
      theme: AppThemeBuilder.build(false),
      darkTheme: AppThemeBuilder.build(true),
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: languageProvider.currentLocale,
      onGenerateTitle: (context) =>
          AppLocalizations.of(context)?.appTitle ?? 'Amde Haymanot',
    );
  }
}
