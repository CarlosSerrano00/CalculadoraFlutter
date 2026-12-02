import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/calculator_engine.dart';

void main() {
  test('Respeta precedencia, paréntesis y potencias', () {
    expect(CalculatorEngine.evaluate('2+3×4'), 14);
    expect(CalculatorEngine.evaluate('(2+3)×4'), 20);
    expect(CalculatorEngine.evaluate('−2^2'), -4);
    expect(CalculatorEngine.evaluate('2^3^2'), 512);
  });

  test('Calcula funciones en grados, porcentaje y constantes', () {
    expect(CalculatorEngine.evaluate('sin(30)'), closeTo(0.5, 1e-12));
    expect(CalculatorEngine.evaluate('cos(60)'), closeTo(0.5, 1e-12));
    expect(CalculatorEngine.evaluate('√(9)+50%'), 3.5);
    expect(CalculatorEngine.evaluate('2π'), closeTo(2 * math.pi, 1e-12));
    expect(CalculatorEngine.evaluate('Ans×2', answer: 4), 8);
  });

  test('Calcula raíces y logaritmos, incluyendo factores implícitos', () {
    expect(CalculatorEngine.evaluate('∛(−8)'), closeTo(-2, 1e-12));
    expect(CalculatorEngine.evaluate('root(4,16)'), closeTo(2, 1e-12));
    expect(CalculatorEngine.evaluate('root(−3,−8)'), closeTo(-0.5, 1e-12));
    expect(CalculatorEngine.evaluate('log(1000)'), closeTo(3, 1e-12));
    expect(CalculatorEngine.evaluate('ln(e)'), closeTo(1, 1e-12));
    expect(CalculatorEngine.evaluate('2root(3,8)'), closeTo(4, 1e-12));
    expect(CalculatorEngine.evaluate('log(root(2,100))'), closeTo(1, 1e-12));
  });

  test('Rechaza índices inválidos y logaritmos fuera de dominio', () {
    for (final expression in [
      'root(0,8)',
      'root(1.5,8)',
      'root(2,−8)',
      'root(−2,0)',
      'root(3)',
      'ln(0)',
      'log(−1)',
    ]) {
      expect(
        () => CalculatorEngine.evaluate(expression),
        throwsA(isA<CalculatorException>()),
        reason: expression,
      );
    }
  });

  test('Informa errores matemáticos y expresiones incompletas', () {
    for (final expression in ['1÷0', '√(−1)', 'tan(90)', '(2+3', '1+']) {
      expect(
        () => CalculatorEngine.evaluate(expression),
        throwsA(isA<CalculatorException>()),
        reason: expression,
      );
    }
    expect(
      () => CalculatorEngine.evaluate('Ans'),
      throwsA(isA<CalculatorException>()),
    );
  });
}
