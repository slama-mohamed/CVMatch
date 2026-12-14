import 'package:cvmatch_app/features/edit_profile/presentation/form/edit_profile_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('validates name, email, and phone before saving', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: EditProfileForm()));

    final fields = find.byType(TextFormField);
    await tester.ensureVisible(fields.at(0));
    await tester.enterText(fields.at(0), '  ');
    await tester.ensureVisible(fields.at(1));
    await tester.enterText(fields.at(1), 'not-an-email');
    await tester.ensureVisible(fields.at(2));
    await tester.enterText(fields.at(2), '123ab');
    await tester.ensureVisible(find.text('Save Changes'));
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your full name.'), findsOneWidget);
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Enter a valid phone number.'), findsOneWidget);
  });

  testWidgets('shows a success message for valid profile data', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: EditProfileForm()));

    await tester.ensureVisible(find.text('Save Changes'));
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Profile updated successfully.'), findsOneWidget);
  });

  testWidgets('asks before leaving with unsaved changes', (tester) async {
    final router = GoRouter(
      initialLocation: '/profile',
      routes: [
        GoRoute(
          path: '/profile',
          builder: (context, state) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => context.push('/edit'),
                child: const Text('Open editor'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/edit',
          builder: (context, state) => const EditProfileForm(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.tap(find.text('Open editor'));
    await tester.pumpAndSettle();

    final nameField = find.byType(TextFormField).first;
    await tester.ensureVisible(nameField);
    await tester.enterText(nameField, 'Mohamed Changed');
    await tester.pump();
    expect(find.text('Mohamed Changed'), findsOneWidget);
    final popScope = tester.widget<PopScope<Object?>>(
      find.byType(PopScope<Object?>),
    );
    expect(popScope.canPop, isFalse);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Profile'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('Open editor'), findsOneWidget);
  });
}
