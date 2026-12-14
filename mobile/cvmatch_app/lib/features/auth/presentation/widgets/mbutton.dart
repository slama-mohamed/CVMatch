import 'package:flutter/material.dart';

class Mbutton extends StatelessWidget {

  final VoidCallback? onPressed;
  final String text;

  const Mbutton({super.key , required this.onPressed , required this.text});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              text,
              style: TextStyle(fontSize: 16),
            ),
          );
  }
}