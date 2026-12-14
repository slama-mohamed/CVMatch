
import 'package:cvmatch_app/features/register_page/presentation/widgets/registerform.dart';
import 'package:flutter/material.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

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

                const Center(
                  child: Icon(
                    Icons.person_add_alt_1,
                    size: 100,
                    color: Colors.blue,
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  'Create Account',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),

                const Divider(
                  color: Colors.blue,
                  thickness: 3,
                  endIndent: 250,
                ),

                const SizedBox(height: 20),

                const Registerform(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
