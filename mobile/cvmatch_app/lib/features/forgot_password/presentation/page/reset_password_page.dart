import 'package:cvmatch_app/features/forgot_password/presentation/form/reset_password_form.dart';
import 'package:flutter/material.dart';

class ResetPasswordPage extends StatelessWidget {
  const ResetPasswordPage({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return ResetPasswordForm(email: email);
  }
}
