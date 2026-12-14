import 'package:flutter/material.dart';

class Mrow extends StatelessWidget {

  final String text;
  final VoidCallback onPressed;
  final String buttonText;
  const Mrow({super.key , required this.text, required this.onPressed, required this.buttonText});

  @override
  Widget build(BuildContext context) {
    return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(text),
            TextButton(
              onPressed: onPressed,
              child:  Text(buttonText),
            ),
          ],
        );
  }
}