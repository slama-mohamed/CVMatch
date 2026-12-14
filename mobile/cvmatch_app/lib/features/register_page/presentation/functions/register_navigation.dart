import 'package:cvmatch_app/core/constants/route_name.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RegisterNavigation {
  static void navigateToLogin(BuildContext context) {
    GoRouter.of(context).pushNamed(RouteName.loginPageName);
  }

}