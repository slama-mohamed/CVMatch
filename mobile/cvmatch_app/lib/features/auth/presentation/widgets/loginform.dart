
import 'package:cvmatch_app/core/constants/route_name.dart';
import 'package:flutter/material.dart';

import 'package:cvmatch_app/features/auth/presentation/functions/login_actions.dart';
import 'package:cvmatch_app/features/auth/presentation/functions/login_navigation.dart';

import 'package:cvmatch_app/features/auth/presentation/widgets/Forgotpasstext.dart';
import 'package:cvmatch_app/features/auth/presentation/widgets/mfield.dart';
import 'package:cvmatch_app/features/auth/presentation/widgets/mrow.dart';
import 'package:cvmatch_app/features/auth/presentation/widgets/mtexte.dart';

import 'package:cvmatch_app/features/register_page/presentation/widgets/mybutton.dart';
import 'package:go_router/go_router.dart';

class Loginform extends StatefulWidget {
  const Loginform({super.key});

  @override
  State<Loginform> createState() => _LoginformState();
}

class _LoginformState extends State<Loginform> {
  final TextEditingController emailController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  final LoginActions loginActions = LoginActions();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // Login function
  Future<void> _handleLogin() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    // Check empty fields
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all fields'),
        ),
      );
      return;
    }

    // Call LoginActions
    try {
      await loginActions.login(
        email: email,
        password: password,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Login successful!'),
        ),
      );

      // Navigate to the home page after successful login
      context.goNamed(RouteName.profilePageName);

    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Login failed: $e'),
        ),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Mtexte(text: 'Email Address'),

        const SizedBox(height: 8),

        Mfield(
          hintText: 'Enter your email address',
          prefixIcon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          controller: emailController,
        ),

        const SizedBox(height: 20),

        const Mtexte(text: 'Password'),

        const SizedBox(height: 8),

        Mfield(
          hintText: 'Enter your password',
          prefixIcon: Icons.lock_outline,
          controller: passwordController,
          obscureText: true,
        ),

        const SizedBox(height: 12),

        Forgotpasstext(
          text: 'Forgot Password?',
          onPressed: () {
            // Forgot password logic will be added later.
          },
        ),

        const SizedBox(height: 15),

        SizedBox(
          height: 50,
          child: Mybutton(
            text: 'Login',
            onPressed: _handleLogin,
          ),
        ),

        const SizedBox(height: 20),

        Mrow(
          text: "Don't have an account?",
          buttonText: 'Register',
          onPressed: () =>
              LoginNavigation.navigateToRegister(context),
        ),
      ],
    );
  }
}
