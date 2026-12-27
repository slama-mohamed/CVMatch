import 'package:cvmatch_app/common/widgets/auth_page_layout.dart';
import 'package:cvmatch_app/features/register_page/presentation/widgets/registerform.dart';
import 'package:flutter/material.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AuthPageLayout(
      icon: Icons.person_add_alt_1,
      title: 'Create Account',
      subtitle: 'Join CVMatch to find the jobs that fit you.',
      child: Registerform(),
    );
  }
}
