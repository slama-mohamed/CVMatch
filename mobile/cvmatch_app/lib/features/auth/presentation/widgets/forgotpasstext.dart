import 'package:flutter/material.dart';

class Forgotpasstext extends StatelessWidget {

  final String text;
  final VoidCallback onPressed;
  const Forgotpasstext({super.key, required this.text, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: onPressed,
            child: Text(text),
          ),
        );
  }
}