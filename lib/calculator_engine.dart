import 'dart:math' as math;

class CalculatorException implements Exception {
  const CalculatorException(this.message);

  final String message;
}

String formatCalculatorNumber(double value) {
  if (value == 0) return '0';
  final rounded = double.parse(value.toStringAsPrecision(12));
  final text = rounded.toString();
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

class CalculatorEngine {
  CalculatorEngine._(this._input, this._answer);

  final String _input;
  final double? _answer;
  int _position = 0;

  static double evaluate(String expression, {double? answer}) {
    final parser = CalculatorEngine._(expression, answer);
    final value = parser._parseExpression();
    if (parser._position != expression.length) {
      throw const CalculatorException('Expresión no válida');
    }
    return parser._finite(value);
  }

  double _parseExpression() {
    var value = _parseTerm();
    while (true) {
      if (_match('+')) {
        value += _parseTerm();
      } else if (_match('−') || _match('-')) {
        value -= _parseTerm();
      } else {
        return _finite(value);
      }
    }
  }

  double _parseTerm() {
    var value = _parseUnary();
    while (true) {
      if (_match('×') || _match('*')) {
        value *= _parseUnary();
      } else if (_match('÷') || _match('/')) {
        final divisor = _parseUnary();
        if (divisor == 0) {
          throw const CalculatorException('No se puede dividir entre cero');
        }
        value /= divisor;
      } else if (_startsImplicitFactor()) {
        value *= _parseUnary();
      } else {
        return _finite(value);
      }
    }
  }

  double _parseUnary() {
    if (_match('−') || _match('-')) return -_parseUnary();
    if (_match('+')) return _parseUnary();
    return _parsePower();
  }

  double _parsePower() {
    var value = _parsePrimary();
    while (_match('%')) {
      value /= 100;
    }
    if (_match('^')) {
      value = math.pow(value, _parseUnary()).toDouble();
    }
    return _finite(value);
  }

  double _parsePrimary() {
    if (_match('(')) {
      final value = _parseExpression();
      _expectClosingParenthesis();
      return value;
    }

    if (_match('root')) {
      if (!_match('(')) {
        throw const CalculatorException('Falta abrir paréntesis');
      }
      final index = _parseExpression();
      if (!_match(',')) {
        throw const CalculatorException('Separa el índice y el número con coma');
      }
      final argument = _parseExpression();
      _expectClosingParenthesis();
      return _root(index, argument);
    }

    for (final function in ['sin', 'cos', 'tan', 'log', 'ln', '√', '∛']) {
      if (_match(function)) {
        if (!_match('(')) {
          throw const CalculatorException('Falta abrir paréntesis');
        }
        final argument = _parseExpression();
        _expectClosingParenthesis();
        return _applyFunction(function, argument);
      }
    }

    if (_match('π')) return math.pi;
    if (_match('Ans')) {
      if (_answer == null) {
        throw const CalculatorException('Todavía no hay un resultado anterior');
      }
      return _answer;
    }
    if (_match('e')) return math.e;

    final number = RegExp(r'^(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?')
        .firstMatch(_input.substring(_position));
    if (number == null) {
      throw const CalculatorException('Expresión incompleta o no válida');
    }
    _position += number.end;
    return _finite(double.parse(number.group(0)!));
  }

  double _applyFunction(String function, double argument) {
    if (function == '√') {
      if (argument < 0) {
        throw const CalculatorException('Raíz de un número negativo');
      }
      return math.sqrt(argument);
    }

    if (function == '∛') return _root(3, argument);
    if (function == 'log' || function == 'ln') {
      if (argument <= 0) {
        throw const CalculatorException('El logaritmo requiere un número positivo');
      }
      return function == 'ln'
          ? math.log(argument)
          : math.log(argument) / math.ln10;
    }

    final radians = argument * math.pi / 180;
    switch (function) {
      case 'sin':
        return math.sin(radians);
      case 'cos':
        return math.cos(radians);
      case 'tan':
        if (math.cos(radians).abs() < 1e-12) {
          throw const CalculatorException('Tangente no definida');
        }
        return math.tan(radians);
      default:
        throw const CalculatorException('Función no válida');
    }
  }

  double _root(double index, double argument) {
    if (index == 0 || index != index.truncateToDouble()) {
      throw const CalculatorException('El índice debe ser un entero distinto de cero');
    }
    if (argument == 0 && index < 0) {
      throw const CalculatorException('No se puede dividir entre cero');
    }
    if (argument < 0 && index.abs() % 2 != 1) {
      throw const CalculatorException('Raíz par de un número negativo');
    }
    final value = math.pow(argument.abs(), 1 / index).toDouble();
    return _finite(argument < 0 ? -value : value);
  }

  bool _startsImplicitFactor() {
    if (_position >= _input.length) return false;
    return [
      '(',
      'π',
      'e',
      'Ans',
      'sin',
      'cos',
      'tan',
      'log',
      'ln',
      'root',
      '√',
      '∛',
    ].any((token) => _input.startsWith(token, _position));
  }

  bool _match(String token) {
    if (!_input.startsWith(token, _position)) return false;
    _position += token.length;
    return true;
  }

  void _expectClosingParenthesis() {
    if (!_match(')')) {
      throw const CalculatorException('Falta cerrar paréntesis');
    }
  }

  double _finite(double value) {
    if (!value.isFinite) {
      throw const CalculatorException('Resultado fuera de rango');
    }
    return value;
  }
}
