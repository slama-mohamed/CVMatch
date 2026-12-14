import 'package:cvmatch_app/features/profile/presentation/widget/profile_section.dart';
import 'package:flutter/material.dart';

class PasswordSecurityTips extends StatelessWidget {
  const PasswordSecurityTips({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfileSectionCard(
      title: 'Password security tips',
      child: const Column(
        children: [
          _SecurityTip(text: 'Use at least 8 characters.'),
          _SecurityTip(text: 'Combine uppercase and lowercase letters.'),
          _SecurityTip(text: 'Include numbers and special characters.'),
          _SecurityTip(text: 'Avoid reusing old passwords.'),
        ],
      ),
    );
  }
}

class _SecurityTip extends StatelessWidget {
  const _SecurityTip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_outline_rounded,
            size: 18,
            color: Color(0xFF2563EB),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, color: Color(0xFF475467)),
            ),
          ),
        ],
      ),
    );
  }
}
