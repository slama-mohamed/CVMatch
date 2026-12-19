
import 'package:cvmatch_app/core/constants/route_name.dart';
import 'package:cvmatch_app/features/profile/presentation/widget/profile_section.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class BuildProfileHeader extends StatelessWidget {
  const BuildProfileHeader({
    super.key,
    required this.fullName,
    required this.email,
    this.professionalTitle,
    required this.onEdit,
  });

  final String fullName;
  final String email;
  final String? professionalTitle;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return ProfileSectionCard(
      title: 'Your profile',
      child: Column(
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 34,
                backgroundColor: Color(0xFFE9F0FF),
                child: Icon(
                  Icons.person_rounded,
                  size: 38,
                  color: Color(0xFF2563EB),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fullName.isEmpty ? 'No name provided' : fullName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF172033),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      email,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF718096),
                      ),
                    ),
                    if (professionalTitle != null &&
                        professionalTitle!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        professionalTitle!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF718096),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: onEdit,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF2563EB),
                side: const BorderSide(color: Color(0xFFD8E3F8)),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.edit_outlined, size: 16),
              label: const Text('Edit Profile'),
            ),
          ),
        ],
      ),
    );
  }
}
