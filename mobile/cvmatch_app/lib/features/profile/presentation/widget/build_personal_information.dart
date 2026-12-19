
import 'package:cvmatch_app/features/profile/presentation/widget/profile_section.dart';
import 'package:flutter/material.dart';

class BuildPersonalInformation extends StatelessWidget {
  const BuildPersonalInformation({
    super.key,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.location,
  });

  final String fullName;
  final String email;
  final String phoneNumber;
  final String location;

  @override
  Widget build(BuildContext context) {
    return ProfileSectionCard(
      title: 'Personal information',
      child: Column(
        children: [
          ProfileInfoRow(
            icon: Icons.badge_outlined,
            label: 'Full name',
            value: fullName.isEmpty ? 'Not provided' : fullName,
          ),
          const ProfileRowDivider(),
          ProfileInfoRow(
            icon: Icons.email_outlined,
            label: 'Email address',
            value: email.isEmpty ? 'Not provided' : email,
          ),
          const ProfileRowDivider(),
          ProfileInfoRow(
            icon: Icons.phone_outlined,
            label: 'Phone number',
            value: phoneNumber.isEmpty ? 'Not provided' : phoneNumber,
          ),
          const ProfileRowDivider(),
          ProfileInfoRow(
            icon: Icons.location_on_outlined,
            label: 'Location',
            value: location.isEmpty ? 'Not provided' : location,
          ),
        ],
      ),
    );
  }
}
