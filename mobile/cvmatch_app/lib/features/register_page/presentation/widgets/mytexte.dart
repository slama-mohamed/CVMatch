import 'package:flutter/material.dart';

class Mytexte extends StatelessWidget {
  const Mytexte({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
          text,
          style: const TextStyle(fontWeight: FontWeight.w600),
        );
  }
}