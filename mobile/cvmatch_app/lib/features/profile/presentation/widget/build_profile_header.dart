
import 'package:cvmatch_app/features/profile/presentation/widget/profile_section.dart';
import 'package:flutter/material.dart';

const Color _blue = Color(0xFF2563EB);
const Color _mutedText = Color(0xFF718096);

class BuildProfileHeader extends StatelessWidget {
  const BuildProfileHeader({super.key});

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature coming soon!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ProfileSectionCard(
      title: 'Your profile',
      child: Row(
        children: [
          const CircleAvatar(
            radius: 34,
            backgroundColor: Color(0xFFE9F0FF),
            child: Icon(
              Icons.person_rounded,
              size: 38,
              color: _blue,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mohamed Slama',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF172033),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'mohamed@example.com',
                  style: TextStyle(
                    fontSize: 13,
                    color: _mutedText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: () => _showComingSoon(
              context,
              'Profile editing',
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: _blue,
              side: const BorderSide(
                color: Color(0xFFD8E3F8),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Edit'),
          ),
        ],
      ),
    );
  }
}
