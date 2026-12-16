import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:termul_mobile/core/theme/termul_theme.dart';
import 'package:termul_mobile/shared/widgets/blink.dart';
import 'package:termul_mobile/shared/widgets/termul_wordmark.dart';

Future<void> _pump(WidgetTester tester, {bool reduceMotion = false}) => tester.pumpWidget(
  MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: const Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: TermulWordmark()),
    ),
  ),
);

TermulWordmarkState _state(WidgetTester tester) => tester.state(find.byType(TermulWordmark));

/// Warna garis bawah pada build terakhir.
Color? _underscoreColor(WidgetTester tester) {
  final rich = tester.widget<RichText>(
    find.descendant(of: find.byType(TermulWordmark), matching: find.byType(RichText)),
  );
  Color? color;
  rich.text.visitChildren((span) {
    if (span is TextSpan && span.text == '_') color = span.style!.color;
    return true;
  });
  return color;
}

void main() {
  testWidgets('garis bawah berkedip dengan lebar tetap', (tester) async {
    await _pump(tester);
    expect(_state(tester).isBlinking, isTrue);
    expect(_underscoreColor(tester), TermulPalette.accent);
    final width = tester.getSize(find.byType(TermulWordmark)).width;

    await tester.pump(blinkHalfPeriod);
    expect(_underscoreColor(tester)!.a, 0);
    expect(tester.getSize(find.byType(TermulWordmark)).width, width);

    await tester.pump(blinkHalfPeriod);
    expect(_underscoreColor(tester), TermulPalette.accent);
  });

  testWidgets('reduce motion: garis bawah diam menyala', (tester) async {
    await _pump(tester, reduceMotion: true);
    expect(_state(tester).isBlinking, isFalse);
    await tester.pump(blinkHalfPeriod * 3);
    expect(_underscoreColor(tester), TermulPalette.accent);
  });

  testWidgets('berhenti dan menyala saat tertutup layar lain', (tester) async {
    await _pump(tester);
    await tester.pump(blinkHalfPeriod);
    expect(_underscoreColor(tester)!.a, 0);

    await tester.pumpWidget(
      const TickerMode(
        enabled: false,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(child: TermulWordmark()),
        ),
      ),
    );
    expect(_state(tester).isBlinking, isFalse);
    expect(_underscoreColor(tester), TermulPalette.accent);
  });

  testWidgets('dibaca pembaca layar sebagai "termul"', (tester) async {
    await _pump(tester);
    expect(find.bySemanticsLabel('termul'), findsOneWidget);
  });
}
