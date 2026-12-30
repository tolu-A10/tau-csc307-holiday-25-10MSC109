
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:personal_expense_budget_tracker/main.dart';

void main() {
  group('Expense Tracker Home Screen', () {
    testWidgets('Displays the dashboard and summary cards',
            (WidgetTester tester) async {
          await tester.pumpWidget(const MyApp());

          expect(find.text('Expense & Budget Tracker'), findsOneWidget);
          expect(find.text('Total Income'), findsOneWidget);
          expect(find.text('Total Expenses'), findsOneWidget);
          expect(find.text('Balance'), findsOneWidget);
          expect(find.text('Recent Transactions'), findsOneWidget);
        });

    testWidgets('Displays empty transaction message',
            (WidgetTester tester) async {
          await tester.pumpWidget(const MyApp());

          expect(
            find.text(
              'No transactions found.\n'
                  'Add a transaction to get started!',
            ),
            findsOneWidget,
          );
        });

    testWidgets('Opens the add transaction screen',
            (WidgetTester tester) async {
          await tester.pumpWidget(const MyApp());

          await tester.tap(find.text('Add Transaction'));
          await tester.pumpAndSettle();

          expect(find.text('Transaction Details'), findsOneWidget);
          expect(find.text('Save Transaction'), findsOneWidget);
        });
  });

  group('Transaction Form Tests', () {
    testWidgets('Displays validation errors for empty fields',
            (WidgetTester tester) async {
          await tester.pumpWidget(const MyApp());

          await tester.tap(find.text('Add Transaction'));
          await tester.pumpAndSettle();

          await tester.tap(find.text('Save Transaction'));
          await tester.pump();

          expect(
            find.text('Please enter a transaction title'),
            findsOneWidget,
          );

          expect(
            find.text('Please enter an amount'),
            findsOneWidget,
          );
        });

    testWidgets('Successfully adds an expense transaction',
            (WidgetTester tester) async {
          await tester.pumpWidget(const MyApp());

          await tester.tap(find.text('Add Transaction'));
          await tester.pumpAndSettle();

          final fields = find.byType(TextFormField);

          await tester.enterText(fields.at(0), 'Lunch');
          await tester.enterText(fields.at(1), '500');

          await tester.tap(find.text('Save Transaction'));
          await tester.pumpAndSettle();

          expect(find.text('Lunch'), findsOneWidget);
          expect(find.textContaining('Food'), findsOneWidget);
          expect(
            find.text('Transaction added successfully'),
            findsOneWidget,
          );
        });
  });
}
