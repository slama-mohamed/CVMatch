
import 'package:flutter/material.dart';

import '../functions/register_actions.dart';
import '../functions/register_navigation.dart';
import 'mybutton.dart';
import 'myrow.dart';
import 'mytexte.dart';
import 'myfield.dart';

class Registerform extends StatefulWidget {
  const Registerform({super.key});

  @override
  State<Registerform> createState() => _RegisterformState();
}

class _RegisterformState extends State<Registerform> {
  final TextEditingController fullNameController =
      TextEditingController();

  final TextEditingController emailController =
      TextEditingController();

  final TextEditingController phoneController =
      TextEditingController();

  final TextEditingController locationController =
      TextEditingController();

  final TextEditingController professionalTitleController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  final TextEditingController confirmPasswordController =
      TextEditingController();

  final RegisterActions registerActions = RegisterActions();

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    locationController.dispose();
    professionalTitleController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  // Register function
  Future<void> _handleRegister() async {
    final fullName = fullNameController.text.trim();
    final email = emailController.text.trim();
    final phoneNumber = phoneController.text.trim();
    final location = locationController.text.trim();
    final professionalTitle =
        professionalTitleController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    // Check required fields
    if (fullName.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all required fields'),
        ),
      );
      return;
    }

    // Check email format
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
        .hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid email address'),
        ),
      );
      return;
    }

    // Check password confirmation
    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Passwords do not match'),
        ),
      );
      return;
    }

    // Call registration action
    try {
      await registerActions.register(
        fullName: fullName,
        email: email,
        password: password,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registration successful!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registration failed: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Full Name
        const Mytexte(text: 'Full Name'),
        const SizedBox(height: 8),
        Myfield(
          hintText: 'Enter your full name',
          prefixIcon: Icons.person_outline,
          controller: fullNameController,
        ),

        const SizedBox(height: 20),

        // Email Address
        const Mytexte(text: 'Email Address'),
        const SizedBox(height: 8),
        Myfield(
          hintText: 'Enter your email address',
          prefixIcon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          controller: emailController,
        ),

        const SizedBox(height: 20),

        // Phone Number
        const Mytexte(text: 'Phone Number (optional)'),
        const SizedBox(height: 8),
        Myfield(
          hintText: 'Enter your phone number',
          prefixIcon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
          controller: phoneController,
        ),

        const SizedBox(height: 20),

        // Location
        const Mytexte(text: 'Location (optional)'),
        const SizedBox(height: 8),
        Myfield(
          hintText: 'City, country',
          prefixIcon: Icons.location_on_outlined,
          controller: locationController,
        ),

        const SizedBox(height: 20),

        // Professional Title
        const Mytexte(text: 'Professional Title (optional)'),
        const SizedBox(height: 8),
        Myfield(
          hintText: 'e.g. Software Engineering Student',
          prefixIcon: Icons.work_outline_rounded,
          controller: professionalTitleController,
        ),

        const SizedBox(height: 20),

        // Password
        const Mytexte(text: 'Password'),
        const SizedBox(height: 8),
        Myfield(
          hintText: 'Enter your password',
          prefixIcon: Icons.lock_outline,
          obscureText: true,
          controller: passwordController,
        ),

        const SizedBox(height: 20),

        // Confirm Password
        const Mytexte(text: 'Confirm Password'),
        const SizedBox(height: 8),
        Myfield(
          hintText: 'Re-enter your password',
          prefixIcon: Icons.lock_outline,
          obscureText: true,
          controller: confirmPasswordController,
        ),

        const SizedBox(height: 25),

        // Register Button
        SizedBox(
          height: 50,
          child: Mybutton(
            text: 'Register',
            onPressed: _handleRegister,
          ),
        ),

        const SizedBox(height: 15),

        // Login Navigation
        Myrow(
          text: 'Already have an account?',
          onPressed: () =>
              RegisterNavigation.navigateToLogin(context),
          buttonText: 'Login',
        ),
      ],
    );
  }
}
