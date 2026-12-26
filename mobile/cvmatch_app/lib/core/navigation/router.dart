import 'package:cvmatch_app/core/constants/route_name.dart';
import 'package:cvmatch_app/features/ai_analysis/presentation/page/ai_analysis_page.dart';
import 'package:cvmatch_app/features/auth/presentation/page/login_page.dart';
import 'package:cvmatch_app/features/cvs/presentation/page/my_cvs_page.dart';
import 'package:cvmatch_app/features/edit_profile/presentation/page/edit_profile_page.dart';
import 'package:cvmatch_app/features/forgot_password/presentation/page/forgot_password_page.dart';
import 'package:cvmatch_app/features/forgot_password/presentation/page/reset_password_page.dart';
import 'package:cvmatch_app/features/history/presentation/page/history_page.dart';
import 'package:cvmatch_app/features/home/presentation/page/home_page.dart';
import 'package:cvmatch_app/features/profile/presentation/widget/profile_form.dart';
import 'package:cvmatch_app/features/change_password/presentation/page/change_password_page.dart';
import 'package:cvmatch_app/features/register_page/presentation/page/register_page.dart';
import 'package:cvmatch_app/features/splash/presentation/page/splash_page.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: RoutePath.splashPagePath,
    routes: [
      GoRoute(
        path: RoutePath.splashPagePath,
        name: RouteName.splashPageName,
        builder: (context, state) => const SplashPage(),
      ),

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
        path: RoutePath.forgotPasswordPagePath,
        name: RouteName.forgotPasswordPageName,
        builder: (context, state) => const ForgotPasswordPage(),
      ),

      GoRoute(
        path: RoutePath.resetPasswordPagePath,
        name: RouteName.resetPasswordPageName,
        // The email comes from the previous page
        redirect: (context, state) =>
            state.extra is String ? null : RoutePath.forgotPasswordPagePath,
        builder: (context, state) =>
            ResetPasswordPage(email: state.extra! as String),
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

      GoRoute(
        path: RoutePath.editProfilePagePath,
        name: RouteName.editProfilePageName,
        builder: (context, state) => const EditProfilePage(),
      ),

      GoRoute(
        path: RoutePath.changePasswordPagePath,
        name: RouteName.changePasswordPageName,
        builder: (context, state) => const ChangePasswordPage(),
      ),

      GoRoute(
        path: RoutePath.homePagePath,
        name: RouteName.homePageName,
        builder: (context, state) => const HomePage(),
      ),

      GoRoute(
        path: RoutePath.myCvsPagePath,
        name: RouteName.myCvsPage,
        builder: (context, state) => const MyCvsPage(),
      ),

      GoRoute(
        path: RoutePath.aiAnalysisPagePath,
        name: RouteName.aiAnalysisPage,
        builder: (context, state) => const AiAnalysisPage(),
      ),
    ],
  );
}
