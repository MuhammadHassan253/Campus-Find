import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campusfind/services/password_policy.dart';
import 'package:campusfind/screens/login_screen.dart';
import 'package:campusfind/widgets/auth_widgets.dart';
import 'package:campusfind/theme/app_theme.dart';

void main() {
  test('password policy rejects each missing requirement', () {
    expect(PasswordPolicy.validate('Aa1!short'), isNotNull);
    expect(PasswordPolicy.validate('campusfind123!'), isNotNull);
    expect(PasswordPolicy.validate('CAMPUSFIND123!'), isNotNull);
    expect(PasswordPolicy.validate('CampusFind!!!'), isNotNull);
    expect(PasswordPolicy.validate('CampusFind123'), isNotNull);
    expect(PasswordPolicy.validate('CampusFind123!'), isNull);
    expect(PasswordPolicy.validate(List.filled(4097, 'A').join()), isNotNull);
    expect(PasswordPolicy.validate(null), isNotNull);
  });
  testWidgets('password visibility is initially hidden and can be toggled', (tester) async {
    final controller = TextEditingController();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: PasswordField(
      label: 'Password', hint: 'Password', controller: controller))));
    expect(tester.widget<EditableText>(find.byType(EditableText)).obscureText, isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(tester.widget<EditableText>(find.byType(EditableText)).obscureText, isFalse);
    await tester.tap(find.byTooltip('Hide password'));
    await tester.pump();
    expect(tester.widget<EditableText>(find.byType(EditableText)).obscureText, isTrue);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });
  testWidgets('forgot password opens recovery form and validates email', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: buildAppTheme(Brightness.light), home: const LoginScreen()));
    final forgot = find.text('Forgot password?');
    await tester.ensureVisible(forgot);
    await tester.tap(forgot);
    await tester.pumpAndSettle();
    expect(find.text('Reset your password'), findsOneWidget);
    await tester.ensureVisible(find.text('Send reset link'));
    await tester.tap(find.text('Send reset link'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email'), findsOneWidget);
  });
}
