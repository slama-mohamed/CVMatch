import 'package:flutter/material.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.userName,
    required this.onProfileTap,
  });

  final String userName;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                userName.isEmpty ? 'Hello!' : 'Hello, $userName!',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF172033),
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                'Ready to improve your career opportunities?',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        IconButton(
          tooltip: 'Open profile',
          onPressed: onProfileTap,
          style: IconButton.styleFrom(
            padding: EdgeInsets.zero,
            fixedSize: const Size(44, 44),
            backgroundColor: const Color(0xFFE9F0FF),
          ),
          icon: const Icon(
            Icons.person_rounded,
            color: Color(0xFF2563EB),
            size: 23,
          ),
        ),
      ],
    );
  }
}
