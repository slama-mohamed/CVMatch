import 'package:cvmatch_app/core/constants/route_name.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LoginNavigation {

  static void navigateToRegister(BuildContext context) {
    GoRouter.of(context).pushNamed(RouteName.registerPageName);
  }

  static void navigateToForgotPassword(BuildContext context) {
    GoRouter.of(context).pushNamed(RouteName.forgotPasswordPageName);
  }

  
}