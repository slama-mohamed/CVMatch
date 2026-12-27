import 'package:cvmatch_app/common/widgets/auth_page_layout.dart';
import 'package:cvmatch_app/features/auth/presentation/widgets/loginform.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AuthPageLayout(
      icon: Icons.description_outlined,
      title: 'Welcome to CVMatch',
      subtitle: 'Log in to compare your CV with job offers.',
      child: Loginform(),
    );
  }
}
