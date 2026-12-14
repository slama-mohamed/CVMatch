import 'package:cvmatch_app/core/constants/route_name.dart';
import 'package:cvmatch_app/features/auth/presentation/page/login_page.dart';
import 'package:cvmatch_app/features/history/presentation/page/history_page.dart';
import 'package:cvmatch_app/features/profile/presentation/widget/profile_form.dart';
import 'package:cvmatch_app/features/register_page/presentation/page/register_page.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: RoutePath.historyPagePath,
    routes: [
      GoRoute(
        path: RoutePath.loginPagePath,
        name: RouteName.loginPageName,
        builder: (context, state) => const LoginPage(),
      ),

      GoRoute(
        path: RoutePath.registerPagePath,
        name: RouteName.registerPageName,
        builder: (context, state) => const RegisterPage(),
      ),

      GoRoute(
        path: RoutePath.historyPagePath,
        name: RouteName.historyPageName,
        builder: (context, state) => const HistoryPage(),
      ),

      GoRoute(
        path: RoutePath.profilePagePath,
        name: RouteName.profilePageName,
        builder: (context, state) => const ProfileForm(),
      ),
    ],
  );
}
