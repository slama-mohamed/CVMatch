import 'package:cvmatch_app/common/widgets/app_text_field.dart';
import 'package:cvmatch_app/core/constants/route_name.dart';
import 'package:cvmatch_app/core/utils/common_function.dart';
import 'package:cvmatch_app/features/forgot_password/presentation/functions/forgot_password_actions.dart';
import 'package:cvmatch_app/features/forgot_password/presentation/widget/reset_page_layout.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ForgotPasswordForm extends StatefulWidget {
  const ForgotPasswordForm({super.key});

  @override
  State<ForgotPasswordForm> createState() => _ForgotPasswordFormState();
}

class _ForgotPasswordFormState extends State<ForgotPasswordForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ResetPageLayout(
        title: 'Forgot Password',
        description:
            'Enter the email address of your account. '
            'We will send you a 6-digit code.',
        buttonText: 'Send Code',
        isLoading: _isLoading,
        onSubmit: _sendCode,
        fields: [
          AppTextField(
            controller: _emailController,
            label: 'Email Address',
            hintText: 'Enter your email address',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: _validateEmail,
          ),
        ],
      ),
    );
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';

    if (email.isEmpty) {
      return 'Enter your email address.';
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid email address.';
    }

    return null;
  }

  Future<void> _sendCode() async {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();

    setState(() => _isLoading = true);

    try {
      await ForgotPasswordActions.sendCode(email: email);

      if (!mounted) return;
      context.pushNamed(RouteName.resetPasswordPageName, extra: email);
    } on DioException catch (error) {
      if (!mounted) return;
      showMessage(
        context,
        errorMessage(error),
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
