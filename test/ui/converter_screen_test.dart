import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thermomikos/app/app.dart';
import 'package:thermomikos/domain/models/conversion_category.dart';
import 'package:thermomikos/state/converter_controller.dart';

void main() {
  group('Thermomikos UI & interaction tests', () {
    testWidgets('displays initial temperature conversion and updates live',
        (WidgetTester tester) async {
      final controller = ConverterController();
      await tester.pumpWidget(ThermomikosApp(controller: controller));

      expect(find.text('Suhu'), findsOneWidget);
      expect(find.text('50'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('numeric_input_field')),
        '100',
      );
      await tester.pump();

      expect(find.text('212'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('bottom_numeric_input_field')),
        '32',
      );
      await tester.pump();

      expect(controller.topInput, '0');
    });

    testWidgets('handles empty and non-numeric input safely without errors',
        (WidgetTester tester) async {
      final controller = ConverterController();
      await tester.pumpWidget(ThermomikosApp(controller: controller));

      final inputFinder = find.byKey(const Key('numeric_input_field'));

      await tester.enterText(inputFinder, '');
      await tester.pump();
      expect(find.text('Masukkan angka untuk mengonversi'), findsOneWidget);

      await tester.enterText(inputFinder, 'bukan_angka');
      await tester.pumpAndSettle();
      expect(find.text('Input harus berupa angka yang valid'), findsOneWidget);
      expect(find.text('—'), findsOneWidget);
    });

    testWidgets('swaps source and target units via seam swap button',
        (WidgetTester tester) async {
      final controller = ConverterController();
      await tester.pumpWidget(ThermomikosApp(controller: controller));

      expect(find.text('50'), findsOneWidget);

      await tester.tap(find.byKey(const Key('swap_units_button')));
      await tester.pumpAndSettle();

      expect(find.text('-12.2222'), findsOneWidget);
    });

    testWidgets('switches category via DropdownButton and updates length units',
        (WidgetTester tester) async {
      final controller = ConverterController();
      await tester.pumpWidget(ThermomikosApp(controller: controller));

      await tester.tap(find.byKey(const Key('category_dropdown')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Panjang').last);
      await tester.pumpAndSettle();

      expect(controller.category, ConversionCategory.length);
      expect(find.text('100'), findsOneWidget);
    });

    testWidgets('changes target unit dropdown and preferences SegmentedButtons',
        (WidgetTester tester) async {
      final controller = ConverterController(
        initialCategory: ConversionCategory.length,
      );
      await tester.pumpWidget(ThermomikosApp(controller: controller));

      await tester.tap(find.byKey(const Key('target_unit_dropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Inci').last);
      await tester.pumpAndSettle();

      expect(find.text('39.3701'), findsOneWidget);

      await tester.tap(find.byKey(const Key('preferences_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('2 Desimal'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      expect(find.text('Length'), findsOneWidget);
      expect(find.text('39.37'), findsOneWidget);
      expect(find.text('Inch'), findsOneWidget);
    });

    testWidgets('clears input via clear button and shows negative length notice',
        (WidgetTester tester) async {
      final controller = ConverterController(
        initialCategory: ConversionCategory.length,
      );
      await tester.pumpWidget(ThermomikosApp(controller: controller));

      await tester.enterText(
        find.byKey(const Key('numeric_input_field')),
        '-12',
      );
      await tester.pumpAndSettle();
      expect(find.text('Panjang umumnya bernilai positif'), findsOneWidget);

      await tester.tap(find.byKey(const Key('clear_input_button')));
      await tester.pumpAndSettle();
      expect(controller.rawInput, isEmpty);
      expect(find.text('Masukkan angka untuk mengonversi'), findsOneWidget);
    });

    testWidgets('renders cleanly across narrow mobile and wide desktop sizes',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const ThermomikosApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(const ThermomikosApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
