import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:untitled1/main.dart';
import 'package:untitled1/utils/conversion_logic.dart';
import 'package:untitled1/utils/cgpa_logic.dart';

void main() {
  group('Home Screen Tests', () {
    testWidgets('Displays the application title and tabs',
            (WidgetTester tester) async {
          await tester.pumpWidget(const MyApp());

          expect(find.text('Smart Student Utility'), findsOneWidget);
          expect(
            find.descendant(
              of: find.byType(TabBar),
              matching: find.text('Unit Converter'),
            ),
            findsOneWidget,
          );

          expect(
            find.descendant(
              of: find.byType(TabBar),
              matching: find.text('CGPA Calculator'),
            ),
            findsOneWidget,
          );
        });
  });

  group('Unit Conversion Tests', () {
    test('Converts Celsius to Fahrenheit', () {
      final result = ConversionLogic.convertTemperature(
        0,
        'Celsius',
        'Fahrenheit',
      );

      expect(result, closeTo(32, 0.001));
    });

    test('Converts metres to centimetres', () {
      final result = ConversionLogic.convertLength(
        1.5,
        'Metres',
        'Centimetres',
      );

      expect(result, closeTo(150, 0.001));
    });

    test('Converts kilograms to pounds', () {
      final result = ConversionLogic.convertWeight(
        1,
        'Kilograms',
        'Pounds',
      );

      expect(result, closeTo(2.2046, 0.001));
    });
  });

  group('CGPA Calculation Tests', () {
    test('Calculates GPA using course credit units', () {
      final courses = [
        Course(name: 'Mathematics', creditUnit: 3, grade: 'A'),
        Course(name: 'English', creditUnit: 2, grade: 'B'),
      ];

      final result = CgpaLogic.calculateGPA(courses);

      expect(result, closeTo(4.6, 0.001));
    });

    test('Returns zero when there are no courses', () {
      final result = CgpaLogic.calculateGPA([]);

      expect(result, 0);
    });

    test('Rejects invalid course grades', () {
      final courses = [
        Course(name: 'Mathematics', creditUnit: 3, grade: 'X'),
      ];

      expect(
            () => CgpaLogic.calculateGPA(courses),
        throwsArgumentError,
      );
    });

    test('Rejects invalid credit units', () {
      final courses = [
        Course(name: 'Mathematics', creditUnit: 0, grade: 'A'),
      ];

      expect(
            () => CgpaLogic.calculateGPA(courses),
        throwsArgumentError,
      );
    });
  });
}
