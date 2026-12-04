import 'package:flutter/material.dart';

/// Application locale provider locked to Amharic (mono-language mode).
class LanguageProvider extends ChangeNotifier {
  static const Locale _amharicLocale = Locale('am');

  Locale get currentLocale => _amharicLocale;

  Future<void> setLocale(Locale locale) async {
    // App is configured as Amharic-only.
  }

  Future<void> toggleLocale() async {
    // App is configured as Amharic-only.
  }
}
