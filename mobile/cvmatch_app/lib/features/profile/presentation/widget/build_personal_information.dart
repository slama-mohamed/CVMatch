import 'package:cvmatch_app/features/profile/presentation/widget/profile_section.dart';
import 'package:flutter/material.dart';

class BuildPersonalInformation extends StatelessWidget {
  const BuildPersonalInformation({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfileSectionCard(
      title: 'Personal information',
      child: const Column(
        children: [
          ProfileInfoRow(
            icon: Icons.badge_outlined,
            label: 'Full name',
            value: 'Mohamed Slama',
          ),
          ProfileRowDivider(),
          ProfileInfoRow(
            icon: Icons.email_outlined,
            label: 'Email address',
            value: 'mohamed@example.com',
          ),
          ProfileRowDivider(),
          ProfileInfoRow(
            icon: Icons.phone_outlined,
            label: 'Phone number',
            value: '+216 20 000 000',
          ),
          ProfileRowDivider(),
          ProfileInfoRow(
            icon: Icons.location_on_outlined,
            label: 'Location',
            value: 'Tunis, Tunisia',
          ),
        ],
      ),
    );
  }
}