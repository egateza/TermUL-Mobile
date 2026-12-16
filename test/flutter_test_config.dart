import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Bahasa HP di tes widget adalah Indonesia, supaya tes yang mencari teks Indonesia tetap berlaku dengan pengaturan
/// bahasa bawaan "Ikuti sistem" (lingkungan tes aslinya en-US). Binding tidak dibuat di sini: tes tanpa binding
/// (mis. klien HTTP sungguhan) tidak boleh ikut kena HTTP tiruan dari `TestWidgetsFlutterBinding`.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  setUp(() {
    if (BindingBase.debugBindingType() == null) return;
    TestWidgetsFlutterBinding.instance.platformDispatcher.localesTestValue = const [Locale('id', 'ID')];
  });
  await testMain();
}
