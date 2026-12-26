import 'package:cvmatch_app/core/constants/route_name.dart';
import 'package:cvmatch_app/core/navigation/router.dart';
import 'package:cvmatch_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_backend.dart';

void main() {
  late FakeBackend backend;

  setUp(() => backend = FakeBackend.install());

  Future<void> open(WidgetTester tester, String path) async {
    tester.view.physicalSize = const Size(720, 2600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    AppRouter.router.go(path);
    await tester.pumpWidget(const CVMatchApp());
    await tester.pumpAndSettle();
  }

  Finder field(String hint) => find.widgetWithText(TextFormField, hint);

  Future<void> login(WidgetTester tester) async {
    await open(tester, RoutePath.loginPagePath);
    await tester.enterText(
      field('Enter your email address'),
      'sara@example.com',
    );
    await tester.enterText(field('Enter your password'), 'Password1');
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
  }

  testWidgets('the logo shows for 3 seconds, then the login page', (
    tester,
  ) async {
    AppRouter.router.go(RoutePath.splashPagePath);
    await tester.pumpWidget(const CVMatchApp());
    await tester.pump(const Duration(milliseconds: 2900));
    expect(find.text('CVMatch'), findsOneWidget);
    expect(find.text('Login'), findsNothing);

    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to CVMatch'), findsOneWidget);
    expect(find.text('CVMatch'), findsNothing);
  });

  testWidgets('login opens the home page', (tester) async {
    backend.answers.addAll({
      'POST /api/auth/login': {'token': 'abc'},
      'GET /api/users/me': {
        'userId': 1,
        'fullName': 'Sara Ben Ali',
        'email': 'sara@example.com',
      },
      'GET /api/analyses': <Object>[],
      'GET /api/cvs': <Object>[],
    });
    await login(tester);

    expect(find.text('Hello, Sara!'), findsOneWidget);
  });

  testWidgets('login explains a wrong password', (tester) async {
    backend.errors['POST /api/auth/login'] = (status: 401, message: 'no');
    await login(tester);

    expect(find.text('Incorrect email or password.'), findsOneWidget);
  });

  testWidgets('login requires both fields', (tester) async {
    await open(tester, RoutePath.loginPagePath);
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(backend.requests, isEmpty);
  });

  Future<void> register(WidgetTester tester) async {
    await open(tester, RoutePath.registerPagePath);
    await tester.enterText(field('Enter your full name'), 'Sara Ben Ali');
    await tester.enterText(
      field('Enter your email address'),
      'sara@example.com',
    );
    await tester.enterText(field('Enter your phone number'), '+216 20 123 456');
    await tester.enterText(field('City, country'), 'Tunis');
    await tester.enterText(field('At least 8 characters'), 'Password1');
    await tester.enterText(field('Re-enter your password'), 'Password1');
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
  }

  testWidgets('registration sends the optional fields', (tester) async {
    backend.answers['POST /api/auth/register'] = {'userId': 1};
    await register(tester);

    final body = backend.bodies['POST /api/auth/register'] as Map;
    expect(body['phoneNumber'], '+216 20 123 456');
    expect(body['location'], 'Tunis');
    expect(body['professionalTitle'], isNull);

    // Then the user can log in
    expect(find.text('Welcome to CVMatch'), findsOneWidget);
    expect(
      find.text('Account created. You can now log in.'),
      findsOneWidget,
    );
  });

  testWidgets('registration shows why it was refused', (tester) async {
    backend.errors['POST /api/auth/register'] = (
      status: 400,
      message: 'This email address is already used.',
    );
    await register(tester);

    expect(find.text('This email address is already used.'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
  });
}
