
import 'package:cvmatch_app/core/constants/route_name.dart';
import 'package:flutter/material.dart';
import 'package:cvmatch_app/features/profile/presentation/widget/profile_section.dart';
import 'package:go_router/go_router.dart';

const Color _blue = Color(0xFF2563EB);
const Color _mutedText = Color(0xFF718096);

class BuildMyCv extends StatelessWidget {
  const BuildMyCv({super.key});

  void _openMyCvs(BuildContext context) {
    GoRouter.of(context).pushNamed(RouteName.myCvsPage);
  }

  @override
  Widget build(BuildContext context) {
    return ProfileSectionCard(
      title: 'My CVs',
      trailing: TextButton(
        onPressed: () => _openMyCvs(context),
        child: const Text('View all'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFE9F0FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.description_outlined,
                  color: _blue,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'My CVs',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF172033),
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Keep your experience up to date',
                      style: TextStyle(
                        fontSize: 13,
                        color: _mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _openMyCvs(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add a new CV'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _blue,
                padding: const EdgeInsets.symmetric(vertical: 13),
                side: const BorderSide(
                  color: Color(0xFFD8E3F8),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
