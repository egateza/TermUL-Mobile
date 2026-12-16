import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:termul_mobile/core/models/app_settings.dart';
import 'package:termul_mobile/l10n/app_locale.dart';
import 'package:termul_mobile/l10n/app_localizations.dart';

Map<String, Object?> _arb(String name) => jsonDecode(File('lib/l10n/$name').readAsStringSync()) as Map<String, Object?>;

Set<String> _messageKeys(Map<String, Object?> arb) => arb.keys.where((k) => !k.startsWith('@')).toSet();

/// Nama placeholder yang dipakai teks: `{nama}` dan `{nama, plural, ...}`. Isi cabang plural (`=1{...}`,
/// `other{...}`) bukan placeholder.
Set<String> _usedPlaceholders(String text) =>
    RegExp(r'(?<![=a-z])\{(\w+)[},]').allMatches(text).map((m) => m.group(1)!).toSet();

void main() {
  final id = _arb('app_id.arb');
  final en = _arb('app_en.arb');

  test('app_en.arb punya key yang sama persis dengan app_id.arb (acuan)', () {
    final idKeys = _messageKeys(id);
    final enKeys = _messageKeys(en);
    expect(idKeys.difference(enKeys), isEmpty, reason: 'belum diterjemahkan ke Inggris');
    expect(enKeys.difference(idKeys), isEmpty, reason: 'tidak ada di app_id.arb');
    expect(en['@@locale'], 'en');
  });

  test('setiap teks Inggris memakai placeholder yang sama dengan teks Indonesia', () {
    for (final key in _messageKeys(id)) {
      final meta = id['@$key'] as Map<String, Object?>?;
      final declared = ((meta?['placeholders'] as Map<String, Object?>?) ?? const {}).keys.toSet();
      expect(_usedPlaceholders(en[key]! as String), declared, reason: key);
    }
  });

  test('setiap teks Indonesia punya deskripsi untuk penerjemah', () {
    for (final key in _messageKeys(id)) {
      final meta = id['@$key'] as Map<String, Object?>?;
      expect(meta?['description'], isA<String>(), reason: key);
    }
  });

  group('resolveAppLocale', () {
    test('pilihan tetap mengabaikan bahasa HP', () {
      expect(resolveAppLocale(AppLanguage.id, const [Locale('en', 'US')]), const Locale('id'));
      expect(resolveAppLocale(AppLanguage.en, const [Locale('id', 'ID')]), const Locale('en'));
    });

    test('ikut sistem: bahasa pertama yang didukung, selain itu Inggris', () {
      expect(resolveAppLocale(AppLanguage.system, const [Locale('id', 'ID')]), const Locale('id'));
      expect(resolveAppLocale(AppLanguage.system, const [Locale('en', 'GB')]), const Locale('en'));
      expect(resolveAppLocale(AppLanguage.system, const [Locale('ja'), Locale('id')]), const Locale('id'));
      expect(resolveAppLocale(AppLanguage.system, const [Locale('ja')]), const Locale('en'));
      expect(resolveAppLocale(AppLanguage.system, const []), const Locale('en'));
    });

    test('teks tanpa BuildContext mengikuti pilihan bahasa', () {
      expect(appLocalizationsFor(AppLanguage.id).settingsTitle, 'Pengaturan');
      expect(appLocalizationsFor(AppLanguage.en).settingsTitle, 'Settings');
      expect(appLocalizationsFor(AppLanguage.en).keepAliveNotifTitle(2), '2 sessions connected');
    });

    test('kedua bahasa terdaftar', () {
      expect(AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet(), {'en', 'id'});
    });
  });
}
