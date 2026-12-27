import 'package:cvmatch_app/common/widgets/app_text_field.dart';
import 'package:cvmatch_app/common/widgets/primary_button.dart';
import 'package:cvmatch_app/core/utils/common_function.dart';
import 'package:cvmatch_app/features/change_password/presentation/widget/password_field.dart';
import 'package:flutter/material.dart';

import '../functions/register_actions.dart';
import '../functions/register_navigation.dart';

class Registerform extends StatefulWidget {
  const Registerform({super.key});

  @override
  State<Registerform> createState() => _RegisterformState();
}

class _RegisterformState extends State<Registerform> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _locationController = TextEditingController();
  final _professionalTitleController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final RegisterActions _registerActions = RegisterActions();

  bool _isLoading = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _professionalTitleController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await _registerActions.register(
        fullName: _fullNameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        phoneNumber: _optional(_phoneController),
        location: _optional(_locationController),
        professionalTitle: _optional(_professionalTitleController),
      );

      if (!mounted) return;
      showMessage(context, 'Account created. You can now log in.');
      RegisterNavigation.navigateToLogin(context);
    } catch (e) {
      if (!mounted) return;
      showMessage(context, errorMessage(e), isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // An empty optional field is sent as "no value"
  String? _optional(TextEditingController controller) {
    final text = controller.text.trim();
    return text.isEmpty ? null : text;
  }

  String? _validateFullName(String? value) {
    return (value ?? '').trim().isEmpty ? 'Enter your full name.' : null;
  }

  String? _validateEmail(String? value) {
    final isValid = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    ).hasMatch((value ?? '').trim());

    return isValid ? null : 'Enter a valid email address.';
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';

    if (password.length < 8) {
      return 'Use at least 8 characters.';
    }

    if (!RegExp(r'[A-Za-z]').hasMatch(password) ||
        !RegExp(r'\d').hasMatch(password)) {
      return 'Include at least one letter and one number.';
    }

    return null;
  }

  String? _validateConfirmation(String? value) {
    return value == _passwordController.text ? null : 'Passwords do not match.';
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            controller: _fullNameController,
            label: 'Full Name',
            hintText: 'Enter your full name',
            icon: Icons.person_outline,
            textCapitalization: TextCapitalization.words,
            validator: _validateFullName,
          ),
          const SizedBox(height: 18),
          AppTextField(
            controller: _emailController,
            label: 'Email Address',
            hintText: 'Enter your email address',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: _validateEmail,
          ),
          const SizedBox(height: 18),
          AppTextField(
            controller: _phoneController,
            label: 'Phone Number (optional)',
            hintText: 'Enter your phone number',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            validator: validateOptionalPhone,
          ),
          const SizedBox(height: 18),
          AppTextField(
            controller: _locationController,
            label: 'Location (optional)',
            hintText: 'City, country',
            icon: Icons.location_on_outlined,
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 18),
          AppTextField(
            controller: _professionalTitleController,
            label: 'Professional Title (optional)',
            hintText: 'e.g. Software Engineering Student',
            icon: Icons.work_outline_rounded,
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 18),
          PasswordField(
            controller: _passwordController,
            label: 'Password',
            hintText: 'At least 8 characters',
            validator: _validatePassword,
          ),
          const SizedBox(height: 18),
          PasswordField(
            controller: _confirmPasswordController,
            label: 'Confirm Password',
            hintText: 'Re-enter your password',
            textInputAction: TextInputAction.done,
            validator: _validateConfirmation,
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            text: 'Register',
            isLoading: _isLoading,
            onPressed: _handleRegister,
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('Already have an account?'),
              TextButton(
                onPressed: () => RegisterNavigation.navigateToLogin(context),
                child: const Text('Login'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
