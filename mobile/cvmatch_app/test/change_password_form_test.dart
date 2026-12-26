import 'package:cvmatch_app/core/constants/route_name.dart';
import 'package:cvmatch_app/features/change_password/presentation/widget/password_strength_indicator.dart';
import 'package:cvmatch_app/features/edit_profile/presentation/form/edit_profile_form.dart';
import 'package:cvmatch_app/features/change_password/presentation/page/change_password_page.dart';
import 'package:cvmatch_app/features/change_password/presentation/form/change_password_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'fake_backend.dart';

void main() {
  late FakeBackend backend;

  setUp(() {
    backend = FakeBackend.install();
    backend.answers['GET /api/users/me'] = {
      'userId': 1,
      'fullName': 'Sara Ben Ali',
      'email': 'sara@example.com',
    };
    backend.answers['PUT /api/users/me/password'] = {'message': 'ok'};
  });

  testWidgets('requires all password fields', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ChangePasswordForm()));

    await tester.ensureVisible(find.text('Update Password'));
    await tester.tap(find.text('Update Password'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your current password.'), findsOneWidget);
    expect(find.text('Enter your new password.'), findsOneWidget);
    expect(find.text('Confirm your new password.'), findsOneWidget);
  });

  testWidgets(
    'validates a different matching password and updates visibility',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ChangePasswordForm()));

      final fields = find.byType(TextFormField);
      final firstEditable = find.descendant(
        of: fields.first,
        matching: find.byType(EditableText),
      );
      expect(tester.widget<EditableText>(firstEditable).obscureText, isTrue);
      await tester.tap(find.byTooltip('Show password').first);
      await tester.pump();
      expect(tester.widget<EditableText>(firstEditable).obscureText, isFalse);

      await tester.ensureVisible(fields.at(0));
      await tester.enterText(fields.at(0), 'Current123');
      await tester.ensureVisible(fields.at(1));
      await tester.enterText(fields.at(1), 'NewPassword123!');
      await tester.ensureVisible(fields.at(2));
      await tester.enterText(fields.at(2), 'NewPassword123!');
      await tester.pump();
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Update Password'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Update Password'));
      await tester.pumpAndSettle();

      expect(find.text('Password updated successfully.'), findsOneWidget);
    },
  );

  testWidgets('shows the reason when the backend refuses', (tester) async {
    backend.answers.clear();
    backend.errors['PUT /api/users/me/password'] = (
      status: 400,
      message: 'Current password is incorrect.',
    );
    await tester.pumpWidget(const MaterialApp(home: ChangePasswordForm()));

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Wrong1234');
    await _submitPasswords(tester, fields, 'NewPass456', 'NewPass456');

    expect(find.text('Current password is incorrect.'), findsOneWidget);
  });

  testWidgets('enforces password rules and confirmation matching', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ChangePasswordForm()));

    final fields = find.byType(TextFormField);
    await tester.ensureVisible(fields.at(0));
    await tester.enterText(fields.at(0), 'Current123');
    await _submitPasswords(tester, fields, 'short1', 'short1');
    expect(
      find.text('New password must contain at least 8 characters.'),
      findsOneWidget,
    );

    await _submitPasswords(tester, fields, 'abcdefgh', 'abcdefgh');
    expect(
      find.text('Include at least one letter and one number.'),
      findsOneWidget,
    );

    await _submitPasswords(tester, fields, 'Current123', 'Current123');
    expect(
      find.text('Choose a password different from your current password.'),
      findsOneWidget,
    );

    await _submitPasswords(tester, fields, 'Different123!', 'DoesNotMatch1');
    expect(find.text('Passwords do not match.'), findsOneWidget);
  });

  testWidgets('shows the correct strength levels', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: PasswordStrengthIndicator(password: 'short')),
    );
    expect(find.text('Weak'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: PasswordStrengthIndicator(password: 'longpass123'),
      ),
    );
    expect(find.text('Medium'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: PasswordStrengthIndicator(password: 'StrongPass123!'),
      ),
    );
    expect(find.text('Strong'), findsOneWidget);
  });

  testWidgets('opens from Edit Profile and returns to it', (tester) async {
    final router = GoRouter(
      initialLocation: '/edit-profile',
      routes: [
        GoRoute(
          path: '/edit-profile',
          builder: (context, state) => const EditProfileForm(),
        ),
        GoRoute(
          path: '/change-password',
          name: RouteName.changePasswordPageName,
          builder: (context, state) => const ChangePasswordPage(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Change Password'));
    await tester.tap(find.text('Change Password'));
    await tester.pumpAndSettle();
    expect(find.text('Change Password'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Profile'), findsOneWidget);
  });
}

Future<void> _submitPasswords(
  WidgetTester tester,
  Finder fields,
  String newPassword,
  String confirmation,
) async {
  await tester.ensureVisible(fields.at(1));
  await tester.enterText(fields.at(1), newPassword);
  await tester.ensureVisible(fields.at(2));
  await tester.enterText(fields.at(2), confirmation);
  tester.testTextInput.hide();
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Update Password'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Update Password'));
  await tester.pumpAndSettle();
}
