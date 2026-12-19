
import 'package:cvmatch_app/features/change_password/presentation/functions/change_password_actions.dart';
import 'package:cvmatch_app/features/change_password/presentation/widget/password_field.dart';
import 'package:cvmatch_app/features/change_password/presentation/widget/password_security_tips.dart';
import 'package:cvmatch_app/features/change_password/presentation/widget/password_strength_indicator.dart';
import 'package:cvmatch_app/features/profile/presentation/widget/profile_section.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ChangePasswordForm extends StatefulWidget {
  const ChangePasswordForm({super.key});

  @override
  State<ChangePasswordForm> createState() => _ChangePasswordFormState();
}

class _ChangePasswordFormState extends State<ChangePasswordForm> {
  static const _background = Color(0xFFF6F8FC);

  final _formKey = GlobalKey<FormState>();

  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isUpdating = false;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: const Text(
          'Change Password',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildSecurityHeader(),
                    const SizedBox(height: 20),
                    _buildPasswordForm(),
                    const SizedBox(height: 20),
                    const PasswordSecurityTips(),
                    const SizedBox(height: 24),
                    _buildActions(context),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSecurityHeader() {
    return ProfileSectionCard(
      title: 'Account security',
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF1FF),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.lock_outline_rounded,
              size: 26,
              color: Color(0xFF2563EB),
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Update Your Password',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF172033),
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Keep your account secure by choosing a strong password.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordForm() {
    return ProfileSectionCard(
      title: 'Password details',
      child: Column(
        children: [
          PasswordField(
            controller: _currentPasswordController,
            label: 'Current Password',
            hintText: 'Enter your current password',
            textInputAction: TextInputAction.next,
            validator: _validateCurrentPassword,
          ),
          const SizedBox(height: 18),
          PasswordField(
            controller: _newPasswordController,
            label: 'New Password',
            hintText: 'Enter your new password',
            textInputAction: TextInputAction.next,
            validator: _validateNewPassword,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          PasswordStrengthIndicator(
            password: _newPasswordController.text,
          ),
          const SizedBox(height: 18),
          PasswordField(
            controller: _confirmPasswordController,
            label: 'Confirm New Password',
            hintText: 'Re-enter your new password',
            textInputAction: TextInputAction.done,
            validator: _validateConfirmation,
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          onPressed: _isUpdating ? null : _updatePassword,
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF2563EB),
            padding: const EdgeInsets.symmetric(vertical: 15),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: _isUpdating
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Update Password'),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: _isUpdating ? null : () => context.pop(),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF475467),
            side: const BorderSide(color: Color(0xFFD0D5DD)),
            padding: const EdgeInsets.symmetric(vertical: 14),
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: const Text('Cancel'),
        ),
      ],
    );
  }

  String? _validateCurrentPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Enter your current password.';
    }
    return null;
  }

  String? _validateNewPassword(String? value) {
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

    if (password == _currentPasswordController.text) {
      return 'Choose a password different from your current password.';
    }

    return null;
  }

  String? _validateConfirmation(String? value) {
    if (value == null || value.isEmpty) {
      return 'Confirm your new password.';
    }

    if (value != _newPasswordController.text) {
      return 'Passwords do not match.';
    }

    return null;
  }

  
Future<void> _updatePassword() async {
  if (!_formKey.currentState!.validate()) return;

  setState(() {
    _isUpdating = true;
  });

  try {
    await ChangePasswordActions.updatePassword(
      currentPassword: _currentPasswordController.text,
      newPassword: _newPasswordController.text,
    );

    if (!mounted) return;

    _currentPasswordController.clear();
    _newPasswordController.clear();
    _confirmPasswordController.clear();

    setState(() {
      _isUpdating = false;
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Password updated successfully.'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.green,
        ),
      );

  } on DioException catch (error) {
    debugPrint('========== PASSWORD ERROR ==========');
    debugPrint('Type: ${error.type}');
    debugPrint('Message: ${error.message}');
    debugPrint('Status: ${error.response?.statusCode}');
    debugPrint('Response: ${error.response?.data}');
    debugPrint('Request URL: ${error.requestOptions.uri}');
    debugPrint('====================================');

    if (!mounted) return;

    String message;

    if (error.response?.statusCode == 400) {
      message = 'Current password is incorrect or new password is invalid.';
    } else if (error.response?.statusCode == 401) {
      message = 'Session expired. Please log in again.';
    } else if (error.response?.statusCode == 404) {
      message = 'User not found.';
    } else if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      message = 'Connection problem. Check your network.';
    } else {
      message = 'Password update failed. Please try again.';
    }

    setState(() {
      _isUpdating = false;
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red,
        ),
      );

  } catch (error) {
    debugPrint('UNEXPECTED ERROR: $error');

    if (!mounted) return;

    setState(() {
      _isUpdating = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('An unexpected error occurred.'),
        backgroundColor: Colors.red,
      ),
    );
  }
}

}
