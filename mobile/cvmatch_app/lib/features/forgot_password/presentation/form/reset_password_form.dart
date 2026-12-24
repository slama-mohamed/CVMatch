import 'dart:async';

import 'package:cvmatch_app/core/constants/route_name.dart';
import 'package:cvmatch_app/features/change_password/presentation/widget/password_field.dart';
import 'package:cvmatch_app/features/change_password/presentation/widget/password_strength_indicator.dart';
import 'package:cvmatch_app/features/forgot_password/presentation/functions/forgot_password_actions.dart';
import 'package:cvmatch_app/features/forgot_password/presentation/widget/reset_page_layout.dart';
import 'package:cvmatch_app/features/forgot_password/presentation/widget/reset_text_field.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

class ResetPasswordForm extends StatefulWidget {
  const ResetPasswordForm({super.key, required this.email});

  final String email;

  @override
  State<ResetPasswordForm> createState() => _ResetPasswordFormState();
}

class _ResetPasswordFormState extends State<ResetPasswordForm> {
  // Same delay as the backend, which ignores faster requests
  static const _resendDelay = 60;

  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();

  Timer? _timer;
  int _secondsLeft = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _startResendDelay();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ResetPageLayout(
        title: 'Reset Password',
        description:
            'If an account exists for ${widget.email}, we sent it a 6-digit '
            'code. It is valid for 10 minutes. Check your spam folder too.',
        buttonText: 'Reset Password',
        isLoading: _isLoading,
        onSubmit: _resetPassword,
        fields: [
          ResetTextField(
            controller: _codeController,
            label: 'Verification Code',
            hintText: 'Enter the 6-digit code',
            icon: Icons.pin_outlined,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            validator: _validateCode,
          ),
          const SizedBox(height: 18),
          PasswordField(
            controller: _passwordController,
            label: 'New Password',
            hintText: 'Enter your new password',
            validator: _validatePassword,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          PasswordStrengthIndicator(password: _passwordController.text),
          const SizedBox(height: 18),
          PasswordField(
            controller: _confirmationController,
            label: 'Confirm New Password',
            hintText: 'Re-enter your new password',
            textInputAction: TextInputAction.done,
            validator: _validateConfirmation,
          ),
        ],
        footer: TextButton(
          onPressed: _isLoading || _secondsLeft > 0 ? null : _resendCode,
          child: Text(
            _secondsLeft > 0
                ? 'Resend code in ${_secondsLeft}s'
                : 'Resend code',
          ),
        ),
      ),
    );
  }

  String? _validateCode(String? value) {
    if (value == null || value.length != 6) {
      return 'Enter the 6-digit code.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';

    if (password.isEmpty) {
      return 'Enter your new password.';
    }

    if (password.length < 8) {
      return 'New password must contain at least 8 characters.';
    }

    if (!RegExp(r'[A-Za-z]').hasMatch(password) ||
        !RegExp(r'\d').hasMatch(password)) {
      return 'Include at least one letter and one number.';
    }

    return null;
  }

  String? _validateConfirmation(String? value) {
    if (value == null || value.isEmpty) {
      return 'Confirm your new password.';
    }

    if (value != _passwordController.text) {
      return 'Passwords do not match.';
    }

    return null;
  }

  void _startResendDelay() {
    _timer?.cancel();
    _secondsLeft = _resendDelay;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _secondsLeft--);
      if (_secondsLeft == 0) timer.cancel();
    });
  }

  Future<void> _resendCode() async {
    await _run(() async {
      await ForgotPasswordActions.sendCode(email: widget.email);

      if (!mounted) return;
      _codeController.clear();
      _startResendDelay();
      showResetMessage(context, 'A new code has been requested.');
    });
  }

  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    await _run(() async {
      await ForgotPasswordActions.resetPassword(
        email: widget.email,
        code: _codeController.text,
        newPassword: _passwordController.text,
      );

      if (!mounted) return;
      showResetMessage(context, 'Password reset. You can now log in.');
      context.goNamed(RouteName.loginPageName);
    });
  }

  // Show the loading state during a request, and its error if it fails
  Future<void> _run(Future<void> Function() request) async {
    setState(() => _isLoading = true);

    try {
      await request();
    } on DioException catch (error) {
      if (!mounted) return;
      showResetMessage(
        context,
        ForgotPasswordActions.errorMessage(error),
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
