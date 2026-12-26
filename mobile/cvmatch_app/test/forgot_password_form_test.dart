import 'package:cvmatch_app/features/forgot_password/presentation/form/forgot_password_form.dart';
import 'package:cvmatch_app/features/forgot_password/presentation/form/reset_password_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('requires a valid email address', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ForgotPasswordForm()));

    await tester.tap(find.text('Send Code'));
    await tester.pump();
    expect(find.text('Enter your email address.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'not-an-email');
    await tester.tap(find.text('Send Code'));
    await tester.pump();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
  });

  testWidgets('requires the code and both passwords', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ResetPasswordForm(email: 'user@example.com')),
    );

    final button = find.widgetWithText(FilledButton, 'Reset Password');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();

    expect(find.text('Enter the 6-digit code.'), findsOneWidget);
    expect(find.text('Enter your new password.'), findsOneWidget);
    expect(find.text('Confirm your new password.'), findsOneWidget);
  });

  testWidgets('allows resending the code after 60 seconds', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ResetPasswordForm(email: 'user@example.com')),
    );
    expect(find.text('Resend code in 60s'), findsOneWidget);

    await tester.pump(const Duration(seconds: 60));
    expect(find.text('Resend code'), findsOneWidget);
  });
}
