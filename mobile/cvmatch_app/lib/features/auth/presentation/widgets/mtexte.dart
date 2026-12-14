import 'package:flutter/material.dart';

class Mtexte extends StatelessWidget {
  final String text;
  const Mtexte({super.key , required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
          text ,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        );
  }
}