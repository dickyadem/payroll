import 'package:flutter_test/flutter_test.dart';
import 'package:payroll/main.dart';

void main() {
  testWidgets('App launches', (WidgetTester tester) async {
    await tester.pumpWidget(const PayrollApp());
    await tester.pump();
  });
}
