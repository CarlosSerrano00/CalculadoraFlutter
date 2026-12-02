import 'package:flutter/material.dart';

import 'calculator_engine.dart';

class _CalculatorPalette {
  const _CalculatorPalette({
    required this.background,
    required this.surface,
    required this.display,
    required this.text,
    required this.muted,
    required this.border,
    required this.number,
    required this.scientific,
    required this.operation,
    required this.action,
    required this.equals,
    required this.accent,
    required this.onAccent,
    required this.error,
    required this.highlight,
  });

  final Color background;
  final Color surface;
  final Color display;
  final Color text;
  final Color muted;
  final Color border;
  final Color number;
  final Color scientific;
  final Color operation;
  final Color action;
  final Color equals;
  final Color accent;
  final Color onAccent;
  final Color error;
  final double highlight;

  static const dark = _CalculatorPalette(
    background: Color(0xFF17131F),
    surface: Color(0xFF282133),
    display: Color(0xFF31283F),
    text: Color(0xFFF5EEFF),
    muted: Color(0xFFD0BEDF),
    border: Color(0xFF0C0911),
    number: Color(0xFF393047),
    scientific: Color(0xFF382A49),
    operation: Color(0xFF604B7D),
    action: Color(0xFF783248),
    equals: Color(0xFFA72948),
    accent: Color(0xFFFFA0B2),
    onAccent: Color(0xFFFFF8FA),
    error: Color(0xFFFFB4AB),
    highlight: 0.08,
  );

  static const light = _CalculatorPalette(
    background: Color(0xFFF5F0FB),
    surface: Color(0xFFFFFBFF),
    display: Color(0xFFE9DEF5),
    text: Color(0xFF282238),
    muted: Color(0xFF62536F),
    border: Color(0xFF282238),
    number: Color(0xFFFFFBFF),
    scientific: Color(0xFF51405F),
    operation: Color(0xFFD1BCEB),
    action: Color(0xFF862B45),
    equals: Color(0xFFA22949),
    accent: Color(0xFF9B2946),
    onAccent: Color(0xFFFFF8FA),
    error: Color(0xFF9B2432),
    highlight: 0.3,
  );
}

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora científica',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8064C7),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  static const _scientificRows = [
    ['sin', 'cos', 'tan', 'log'],
    ['ln', '√', '∛', 'ⁿ√'],
    ['x²', '^', 'π', 'e'],
    ['%', '(', ')', ','],
  ];
  static const _mainRows = [
    ['C', '⌫', 'Ans', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '−'],
    ['1', '2', '3', '+'],
    ['0', '.', '='],
  ];

  String _expression = '';
  String _result = '0';
  double? _answer;
  bool _calculated = false;
  bool _hasError = false;
  bool _darkMode = true;
  final List<({String expression, String result})> _history = [];

  void _onButtonPressed(String button) {
    setState(() {
      if (button == 'C') {
        _expression = '';
        _result = '0';
        _calculated = false;
        _hasError = false;
        return;
      }

      if (button == '⌫') {
        if (_expression.isNotEmpty) {
          final token = [
            'sin(',
            'cos(',
            'tan(',
            'log(',
            'ln(',
            'root(',
            '√(',
            '∛(',
            'Ans',
          ].where(_expression.endsWith);
          final length = token.isEmpty ? 1 : token.first.length;
          _expression = _expression.substring(0, _expression.length - length);
        }
        _calculated = false;
        _hasError = false;
        _result = '0';
        return;
      }

      if (button == '=') {
        if (_expression.isEmpty) return;
        try {
          final value = CalculatorEngine.evaluate(_expression, answer: _answer);
          _answer = value;
          _result = formatCalculatorNumber(value);
          _history.add((expression: _expression, result: _result));
          _hasError = false;
          _calculated = true;
        } on CalculatorException catch (error) {
          _result = error.message;
          _hasError = true;
          _calculated = false;
        }
        return;
      }

      if (_calculated) {
        if (['+', '−', '×', '÷', '^', '%', 'x²'].contains(button)) {
          _expression = _result;
        } else {
          _expression = '';
        }
        _calculated = false;
      }

      if (_hasError) {
        _result = '0';
        _hasError = false;
      }

      final endsWithValue =
          _expression.endsWith(')') ||
          _expression.endsWith('π') ||
          _expression.endsWith('e') ||
          _expression.endsWith('Ans') ||
          _expression.endsWith('%');
      if ((RegExp(r'^[0-9.]$').hasMatch(button) && endsWithValue) ||
          (button == 'e' &&
              _expression.isNotEmpty &&
              RegExp(r'[0-9.]$').hasMatch(_expression))) {
        _expression += '×';
      }

      switch (button) {
        case 'sin':
        case 'cos':
        case 'tan':
        case 'log':
        case 'ln':
          _expression += '$button(';
        case '√':
        case '∛':
          _expression += '$button(';
        case 'ⁿ√':
          _expression += 'root(';
        case 'x²':
          _expression += '^2';
        default:
          _expression += button;
      }
    });
  }

  void _showHistory(_CalculatorPalette palette) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: palette.surface,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, updateSheet) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Historial',
                        style: TextStyle(
                          color: palette.text,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    if (_history.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          setState(_history.clear);
                          updateSheet(() {});
                        },
                        child: Text(
                          'Borrar historial',
                          style: TextStyle(
                            color: palette.accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                Flexible(
                  child: _history.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 32),
                          child: Text(
                            'Aún no hay cálculos.',
                            style: TextStyle(color: palette.muted),
                          ),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          itemCount: _history.length,
                          separatorBuilder: (context, index) =>
                              Divider(color: palette.muted),
                          itemBuilder: (context, index) {
                            final entry = _history[_history.length - 1 - index];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                entry.expression,
                                style: TextStyle(color: palette.muted),
                              ),
                              subtitle: Text(
                                '= ${entry.result}',
                                style: TextStyle(
                                  color: palette.text,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = _darkMode
        ? _CalculatorPalette.dark
        : _CalculatorPalette.light;
    final controlStyle = IconButton.styleFrom(
      backgroundColor: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: palette.border, width: 2),
      ),
    );
    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [palette.equals, palette.action],
                          ),
                          border: Border.all(color: palette.border, width: 2),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: palette.border,
                              offset: const Offset(3, 3),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.calculate_rounded,
                          color: palette.onAccent,
                          size: 23,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'CALCULADORA',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: palette.text,
                                fontWeight: FontWeight.w900,
                                fontSize: 17,
                                letterSpacing: 0.8,
                              ),
                            ),
                            Text(
                              'CIENTÍFICA',
                              style: TextStyle(
                                color: palette.accent,
                                fontWeight: FontWeight.w800,
                                fontSize: 10,
                                letterSpacing: 2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Historial',
                        color: palette.text,
                        style: controlStyle,
                        onPressed: () => _showHistory(palette),
                        icon: const Icon(Icons.history_rounded),
                      ),
                      IconButton(
                        tooltip: _darkMode ? 'Modo claro' : 'Modo oscuro',
                        color: palette.text,
                        style: controlStyle,
                        onPressed: () => setState(() => _darkMode = !_darkMode),
                        icon: Icon(
                          _darkMode
                              ? Icons.light_mode_rounded
                              : Icons.dark_mode_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 4, bottom: 4),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color.lerp(
                                palette.display,
                                Colors.white,
                                palette.highlight,
                              )!,
                              palette.display,
                            ],
                          ),
                          border: Border.all(color: palette.border, width: 2.5),
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(
                              color: palette.border,
                              offset: const Offset(4, 4),
                            ),
                            const BoxShadow(
                              color: Color(0x337F6FA0),
                              blurRadius: 16,
                              offset: Offset(0, 7),
                            ),
                          ],
                        ),
                        alignment: Alignment.bottomRight,
                        child: SingleChildScrollView(
                          reverse: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'TU OPERACIÓN',
                                      style: TextStyle(
                                        color: palette.muted,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.4,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: palette.action,
                                      border: Border.all(
                                        color: palette.border,
                                        width: 1.5,
                                      ),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'GRADOS',
                                      style: TextStyle(
                                        color: palette.onAccent,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                reverse: true,
                                child: Text(
                                  _expression.isEmpty ? '0' : _expression,
                                  key: const ValueKey('expression'),
                                  style: TextStyle(
                                    fontSize: 23,
                                    fontWeight: FontWeight.w600,
                                    color: palette.muted,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 5),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                reverse: true,
                                child: Text(
                                  _result,
                                  key: const ValueKey('result'),
                                  style: TextStyle(
                                    fontSize: _hasError ? 19 : 40,
                                    fontWeight: FontWeight.w900,
                                    color: _hasError
                                        ? palette.error
                                        : palette.text,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    flex: 7,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final height = constraints.maxHeight.clamp(
                          368.0,
                          double.infinity,
                        );
                        return SingleChildScrollView(
                          key: const ValueKey('keypad'),
                          child: SizedBox(
                            height: height,
                            child: Column(
                              children: [
                                for (final row in _scientificRows)
                                  SizedBox(
                                    height: 35,
                                    child: _buttonRow(row, scientific: true),
                                  ),
                                const SizedBox(height: 8),
                                for (final row in _mainRows)
                                  Expanded(child: _buttonRow(row)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buttonRow(List<String> labels, {bool scientific = false}) {
    return Row(
      children: [
        for (final label in labels)
          Expanded(
            flex: label == '=' ? 2 : 1,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 3,
                vertical: scientific ? 1 : 2,
              ),
              child: CalculatorButton(
                label: label,
                darkMode: _darkMode,
                scientific: scientific,
                onPressed: () => _onButtonPressed(label),
              ),
            ),
          ),
      ],
    );
  }
}

class CalculatorButton extends StatelessWidget {
  const CalculatorButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.darkMode,
    this.scientific = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool darkMode;
  final bool scientific;

  @override
  Widget build(BuildContext context) {
    final palette = darkMode
        ? _CalculatorPalette.dark
        : _CalculatorPalette.light;
    final isOperator = ['÷', '×', '−', '+', '^', '='].contains(label);
    final isAction = ['C', '⌫'].contains(label);
    final color = scientific
        ? palette.scientific
        : label == '='
        ? palette.equals
        : isAction
        ? palette.action
        : isOperator
        ? palette.operation
        : palette.number;
    final radius = BorderRadius.circular(16);
    return Padding(
      padding: const EdgeInsets.only(right: 3, bottom: 3),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(color: palette.border, offset: const Offset(3, 3)),
            const BoxShadow(
              color: Color(0x33766A84),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(
                    color,
                    Colors.white,
                    scientific ? 0.08 : palette.highlight,
                  )!,
                  color,
                ],
              ),
              border: Border.all(color: palette.border, width: 2),
              borderRadius: radius,
            ),
            child: InkWell(
              borderRadius: radius,
              onTap: onPressed,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Text(
                      label,
                      style: TextStyle(
                        color: scientific || isAction || label == '='
                            ? palette.onAccent
                            : palette.text,
                        fontSize: scientific ? 16 : 21,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
