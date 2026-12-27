import 'package:cvmatch_app/common/widgets/app_text_field.dart';
import 'package:cvmatch_app/common/widgets/primary_button.dart';
import 'package:cvmatch_app/core/constants/route_name.dart';
import 'package:cvmatch_app/core/utils/common_function.dart';
import 'package:cvmatch_app/features/auth/presentation/functions/login_actions.dart';
import 'package:cvmatch_app/features/auth/presentation/functions/login_navigation.dart';
import 'package:cvmatch_app/features/change_password/presentation/widget/password_field.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class Loginform extends StatefulWidget {
  const Loginform({super.key});

  @override
  State<Loginform> createState() => _LoginformState();
}

class _LoginformState extends State<Loginform> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final LoginActions _loginActions = LoginActions();

  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await _loginActions.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;
      context.goNamed(RouteName.homePageName);
    } catch (e) {
      if (!mounted) return;
      showMessage(
        context,
        errorMessage(e, unauthorized: 'Incorrect email or password.'),
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            controller: _emailController,
            label: 'Email Address',
            hintText: 'Enter your email address',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (value) => (value ?? '').trim().isEmpty
                ? 'Enter your email address.'
                : null,
          ),
          const SizedBox(height: 18),
          PasswordField(
            controller: _passwordController,
            label: 'Password',
            hintText: 'Enter your password',
            textInputAction: TextInputAction.done,
            validator: (value) =>
                (value ?? '').isEmpty ? 'Enter your password.' : null,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () =>
                  LoginNavigation.navigateToForgotPassword(context),
              child: const Text('Forgot Password?'),
            ),
          ),
          const SizedBox(height: 8),
          PrimaryButton(
            text: 'Login',
            isLoading: _isLoading,
            onPressed: _handleLogin,
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text("Don't have an account?"),
              TextButton(
                onPressed: () => LoginNavigation.navigateToRegister(context),
                child: const Text('Register'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
