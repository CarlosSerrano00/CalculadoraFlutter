import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('Calcula una operación y continúa con el resultado', (
    tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    for (final button in ['2', '+', '3', '×', '4', '=']) {
      await tester.tap(find.widgetWithText(CalculatorButton, button));
      await tester.pump();
    }
    expect(find.text('14'), findsOneWidget);

    for (final button in ['+', '1', '=']) {
      await tester.tap(find.widgetWithText(CalculatorButton, button));
      await tester.pump();
    }
    expect(find.text('15'), findsOneWidget);
  });

  testWidgets('Muestra un error y permite corregir la expresión', (
    tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    for (final button in ['1', '÷', '0', '=']) {
      await tester.tap(find.widgetWithText(CalculatorButton, button));
      await tester.pump();
    }
    expect(find.text('No se puede dividir entre cero'), findsOneWidget);

    for (final button in ['⌫', '2', '=']) {
      await tester.tap(find.widgetWithText(CalculatorButton, button));
      await tester.pump();
    }
    expect(find.text('0.5'), findsOneWidget);
  });

  testWidgets('Los botones caben en una pantalla de teléfono', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CalculatorApp());
    expect(tester.takeException(), isNull);
    expect(find.text('Ans'), findsOneWidget);
    await tester.tap(find.text('Ans'));
    await tester.pump();
    await tester.tap(find.text('='));
    await tester.pump();
    expect(find.text('Todavía no hay un resultado anterior'), findsOneWidget);
  });

  testWidgets('Inserta multiplicación al combinar e con números', (
    tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    for (final button in ['2', 'e', '2', '=']) {
      await tester.tap(find.widgetWithText(CalculatorButton, button));
      await tester.pump();
    }

    expect(find.text('2×e×2'), findsOneWidget);
    expect(find.text('10.8731273138'), findsOneWidget);
  });

  testWidgets('Permite desplazar los botones en una pantalla horizontal', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(568, 320);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CalculatorApp());
    await tester.drag(find.byKey(const ValueKey('keypad')), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.widgetWithText(CalculatorButton, 'Ans'));
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const ValueKey('expression'))).data, 'Ans');
  });

  testWidgets('Permite introducir una raíz de índice y un logaritmo', (
    tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    for (final button in ['ⁿ√', '3', ',', '8', ')', '+', 'log', '1', '0', '0', ')', '=']) {
      await tester.tap(find.widgetWithText(CalculatorButton, button));
      await tester.pump();
    }

    expect(tester.widget<Text>(find.byKey(const ValueKey('result'))).data, '4');
  });

  testWidgets('El historial guarda cálculos válidos y puede borrarse', (
    tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    await tester.tap(find.byTooltip('Historial'));
    await tester.pumpAndSettle();
    expect(find.text('Aún no hay cálculos.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    for (final button in ['2', '+', '3', '=', '÷', '0', '=']) {
      await tester.tap(find.widgetWithText(CalculatorButton, button));
      await tester.pump();
    }

    await tester.tap(find.byTooltip('Historial'));
    await tester.pumpAndSettle();
    expect(find.text('2+3'), findsOneWidget);
    expect(find.text('= 5'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(BottomSheet), matching: find.text('5÷0')),
      findsNothing,
    );

    await tester.tap(find.text('Borrar historial'));
    await tester.pumpAndSettle();
    expect(find.text('Aún no hay cálculos.'), findsOneWidget);
  });

  testWidgets('Cambiar el tema conserva la operación y el historial', (
    tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());
    for (final button in ['2', '+', '3', '=']) {
      await tester.tap(find.widgetWithText(CalculatorButton, button));
      await tester.pump();
    }

    await tester.tap(find.byTooltip('Modo claro'));
    await tester.pump();
    expect(find.byTooltip('Modo oscuro'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const ValueKey('result'))).data, '5');
    await tester.tap(find.byTooltip('Historial'));
    await tester.pumpAndSettle();
    expect(find.text('= 5'), findsOneWidget);
  });
}
