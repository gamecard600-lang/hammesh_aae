import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hammesh_aae/widgets/math_text.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MathTexConverter tests for all 11 reference equations', () {
    test('Reference Equation 1: h_f = \\frac{fLV^2}{2gD}', () {
      final input = r'h_f = \frac{fLV^2}{2gD}';
      final tex = MathTexConverter.toTex(input);
      expect(tex, contains(r'\frac{fLV^2}{2gD}'));
    });

    test('Reference Equation 2: f = \\frac{64}{Re}', () {
      final input = r'f = \frac{64}{Re}';
      final tex = MathTexConverter.toTex(input);
      expect(tex, contains(r'\frac{64}{Re}'));
    });

    test('Reference Equation 3: f = \\frac{0.316}{Re^{0.25}}', () {
      final input = r'f = \frac{0.316}{Re^{0.25}}';
      final tex = MathTexConverter.toTex(input);
      expect(tex, contains(r'\frac{0.316}{Re^{0.25}}'));
    });

    test('Reference Equation 4: h_e = \\frac{(V_1-V_2)^2}{2g}', () {
      final input = r'h_e = \frac{(V_1-V_2)^2}{2g}';
      final tex = MathTexConverter.toTex(input);
      expect(tex, contains(r'\frac{(V_1-V_2)^2}{2g}'));
    });

    test('Reference Equation 5: h_c = \\frac{V_2^2}{2g}\\left(\\frac{1}{C_c}-1\\right)^2', () {
      final input = r'h_c = \frac{V_2^2}{2g}\left(\frac{1}{C_c}-1\right)^2';
      final tex = MathTexConverter.toTex(input);
      expect(tex, contains(r'\frac{V_2^2}{2g}'));
    });

    test('Reference Equation 6: h_i = 0.5\\frac{V^2}{2g}', () {
      final input = r'h_i = 0.5\frac{V^2}{2g}';
      final tex = MathTexConverter.toTex(input);
      expect(tex, contains(r'0.5\frac{V^2}{2g}'));
    });

    test('Reference Equation 7: h_o = \\frac{V^2}{2g}', () {
      final input = r'h_o = \frac{V^2}{2g}';
      final tex = MathTexConverter.toTex(input);
      expect(tex, contains(r'\frac{V^2}{2g}'));
    });

    test('Reference Equation 8: z+\\frac{P}{\\rho g}', () {
      final input = r'z+\frac{P}{\rho g}';
      final tex = MathTexConverter.toTex(input);
      expect(tex, contains(r'\frac{P}{\rho g}'));
    });

    test('Reference Equation 9: z+\\frac{P}{\\rho g}+\\frac{V^2}{2g}', () {
      final input = r'z+\frac{P}{\rho g}+\frac{V^2}{2g}';
      final tex = MathTexConverter.toTex(input);
      expect(tex, contains(r'\frac{P}{\rho g}'));
      expect(tex, contains(r'\frac{V^2}{2g}'));
    });

    test('Reference Equation 10: Q=Q_1+Q_2', () {
      final input = r'Q=Q_1+Q_2';
      final tex = MathTexConverter.toTex(input);
      expect(tex, contains(r'Q_1'));
      expect(tex, contains(r'Q_2'));
    });

    test('Reference Equation 11: \\Delta P=\\rho CV', () {
      final input = r'\Delta P=\rho CV';
      final tex = MathTexConverter.toTex(input);
      expect(tex, contains(r'\Delta'));
      expect(tex, contains(r'\rho'));
    });
  });

  group('MathText Widget rendering tests', () {
    testWidgets('renders MathText widget without errors', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                MathText(r'h_f = \frac{fLV^2}{2gD}'),
                MathText(r'h_e = \frac{(V_1-V_2)^2}{2g}'),
                MathText('0.5 V^2 / 2g'),
              ],
            ),
          ),
        ),
      );
      expect(find.byType(MathText), findsNWidgets(3));
    });
  });
}
