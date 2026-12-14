import 'package:flutter/material.dart';
import 'package:cvmatch_app/features/auth/presentation/widgets/loginform.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                // Logo
                const Center(
                  child: Icon(
                    Icons.description_outlined,
                    size: 100,
                    color: Colors.blue,
                  ),
                ),

                const SizedBox(height: 20),

                // Title
                Text(
                  'Welcome to CVMatch',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),

                const Divider(
                  color: Colors.blue,
                  height: 20,
                  thickness: 3,
                  endIndent: 250,
                ),

                const SizedBox(height: 20),

                // Login Form
                const Loginform(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}