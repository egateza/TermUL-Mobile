import 'dart:ui' show Locale, PlatformDispatcher;

import '../core/models/app_settings.dart';
import 'app_localizations.dart';

/// Locale antarmuka untuk [language]. [AppLanguage.system] memakai bahasa pertama di daftar bahasa HP
/// ([system], bawaan `PlatformDispatcher.instance.locales`) yang didukung, atau Inggris bila tidak ada.
Locale resolveAppLocale(AppLanguage language, [List<Locale>? system]) => switch (language) {
  AppLanguage.id => const Locale('id'),
  AppLanguage.en => const Locale('en'),
  AppLanguage.system => _fromSystem(system ?? PlatformDispatcher.instance.locales),
};

Locale _fromSystem(List<Locale> system) {
  for (final locale in system) {
    for (final supported in AppLocalizations.supportedLocales) {
      if (supported.languageCode == locale.languageCode) return supported;
    }
  }
  return const Locale('en');
}

/// Teks untuk tempat tanpa `BuildContext` (notifikasi yang disusun di latar belakang).
AppLocalizations appLocalizationsFor(AppLanguage language) => lookupAppLocalizations(resolveAppLocale(language));
