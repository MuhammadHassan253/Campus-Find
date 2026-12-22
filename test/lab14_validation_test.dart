import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campusfind/screens/login_screen.dart';
import 'package:campusfind/screens/report_item_screen.dart';
import 'package:campusfind/theme/app_theme.dart';

void main() {
  testWidgets('empty login is blocked before Firebase auth', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: buildAppTheme(Brightness.light), home: const LoginScreen()));
    final button = find.text('Login');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
  });
  testWidgets('empty report is blocked before Firestore write', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: buildAppTheme(Brightness.light), home: const ReportItemScreen(isLost: true)));
    final button = find.text('Submit report');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('Enter the item name'), findsOneWidget);
    expect(find.text('Enter the date'), findsOneWidget);
  });
}
