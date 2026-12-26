import 'package:cvmatch_app/core/constants/route_name.dart';
import 'package:cvmatch_app/core/navigation/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_backend.dart';

Map<String, Object> savedAnalysis(int id, String title, double score) => {
  'id': id,
  'cvId': 1,
  'cvFileName': 'cv.pdf',
  'jobOfferId': id,
  'jobTitle': title,
  'globalScore': score,
  'createdAt': '2026-12-25T10:00:00',
};

void main() {
  late FakeBackend backend;

  setUp(() {
    backend = FakeBackend.install();

    backend.answers.addAll({
      'GET /api/users/me': {
        'userId': 1,
        'fullName': 'Sara Ben Ali',
        'email': 'sara@example.com',
      },
      'GET /api/analyses': [
        savedAnalysis(4, 'Flutter Developer', 90),
        savedAnalysis(3, 'Java Developer', 70),
        savedAnalysis(2, 'Data Analyst', 50),
        savedAnalysis(1, 'Oldest Job', 30),
      ],
      'GET /api/cvs': [
        {'id': 1, 'fileName': 'cv.pdf', 'uploadedAt': null},
        {'id': 2, 'fileName': 'cv2.pdf', 'uploadedAt': null},
      ],
    });
  });

  Future<void> open(WidgetTester tester, String path) async {
    tester.view.physicalSize = const Size(720, 3200);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    AppRouter.router.go(path);
    await tester.pumpWidget(
      MaterialApp.router(routerConfig: AppRouter.router),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('home shows the data of the connected user', (tester) async {
    await open(tester, RoutePath.homePagePath);

    expect(find.text('Hello, Sara!'), findsOneWidget);
    expect(find.text('4'), findsOneWidget); // analyses
    expect(find.text('60%'), findsOneWidget); // average of the 4 scores
    expect(find.text('2'), findsOneWidget); // CVs

    // Only the 3 newest analyses
    expect(find.text('Flutter Developer'), findsOneWidget);
    expect(find.text('Data Analyst'), findsOneWidget);
    expect(find.text('Oldest Job'), findsNothing);
  });

  testWidgets('home of a new user has no analysis', (tester) async {
    backend.answers['GET /api/analyses'] = <Object>[];
    await open(tester, RoutePath.homePagePath);

    expect(find.text('0%'), findsOneWidget);
    expect(
      find.text('No analyses yet. Start your first one above!'),
      findsOneWidget,
    );
  });

  testWidgets('home can retry after an error', (tester) async {
    final profile = backend.answers.remove('GET /api/users/me')!;
    await open(tester, RoutePath.homePagePath);
    expect(find.text('Unable to load your activity.'), findsOneWidget);

    backend.answers['GET /api/users/me'] = profile;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Hello, Sara!'), findsOneWidget);
  });

  testWidgets('My CVs opens and home refreshes on return', (tester) async {
    await open(tester, RoutePath.homePagePath);

    await tester.tap(find.text('My CVs'));
    await tester.pumpAndSettle();
    expect(find.text('2 CVs saved'), findsOneWidget);

    backend.answers['GET /api/cvs'] = <Object>[];
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('opens a saved analysis from the history', (tester) async {
    backend.answers['GET /api/analyses/4'] = {
      'id': 4,
      'cvFileName': 'cv.pdf',
      'jobTitle': 'Flutter Developer',
      'globalScore': 90.0,
      'matchedSkills': ['Dart', 'Git'],
      'missingSkills': ['Docker'],
      'extraSkills': <String>[],
      'recommendations': [
        {'title': 'Learn Docker', 'detail': 'Try a course.', 'priority': 'high'},
      ],
    };
    await open(tester, RoutePath.historyPagePath);

    await tester.tap(find.text('Flutter Developer'));
    await tester.pumpAndSettle();

    expect(find.text('Analysis Details'), findsOneWidget);
    expect(find.text('90%'), findsOneWidget);
    expect(find.text('Excellent'), findsOneWidget);
    expect(find.text('2 of 3 skills found in your CV'), findsOneWidget);
    expect(find.text('Docker'), findsOneWidget);
    expect(find.text('Learn Docker'), findsOneWidget);
    expect(find.text('High priority'), findsOneWidget);
    // Not saved in the database
    expect(find.text('How the score is calculated'), findsNothing);
  });

  testWidgets('a saved analysis that cannot be loaded shows an error', (
    tester,
  ) async {
    await open(tester, RoutePath.historyPagePath);

    await tester.tap(find.text('Flutter Developer'));
    await tester.pumpAndSettle();
    expect(find.text('Unable to load this analysis.'), findsOneWidget);
  });

  Future<void> fillAndAnalyze(WidgetTester tester) async {
    await open(tester, RoutePath.aiAnalysisPagePath);

    await tester.tap(find.text('Choose a CV'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('cv.pdf').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).first,
      'We are looking for a Flutter developer.',
    );
    await tester.tap(find.text('Analyze my CV'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the full result after an analysis', (tester) async {
    backend.answers['POST /api/analyses'] = {
      'score': 64,
      'filename': 'cv.pdf',
      'job': {'title': null},
      'breakdown': [
        {'label': 'Experience', 'score': 50, 'weight': 15},
      ],
      'matched_skills': [
        {'name': 'Dart', 'importance': 'required'},
      ],
      'missing_skills': [
        {'name': 'Kotlin', 'importance': 'nice_to_have'},
      ],
      'extra_skills': ['Linux'],
      'recommendations': <Object>[],
      'warnings': <String>[],
    };
    await fillAndAnalyze(tester);

    expect(find.text('Analysis Result'), findsOneWidget);
    expect(find.text('64%'), findsOneWidget);
    expect(find.text('Good'), findsOneWidget);
    expect(find.text('Untitled job offer'), findsOneWidget);
    expect(find.text('Counts for 15% of the score'), findsOneWidget);
    expect(find.text('Kotlin (optional)'), findsOneWidget);
    expect(find.text('Linux'), findsOneWidget);
  });

  testWidgets('a failed analysis shows a clear message', (tester) async {
    await fillAndAnalyze(tester);

    expect(backend.requests, contains('POST /api/analyses'));
    expect(find.textContaining('The analysis failed.'), findsOneWidget);
    expect(find.text('Analysis Result'), findsNothing);
  });
}
