import 'package:cvmatch_app/core/constants/route_name.dart';
import 'package:cvmatch_app/features/profile/presentation/widget/profile_section.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AccountInformationSection extends StatelessWidget {
  const AccountInformationSection({
    super.key,
    required this.accountEmail,
    required this.creationDate,
  });

  final String accountEmail;
  final String creationDate;

  @override
  Widget build(BuildContext context) {
    return ProfileSectionCard(
      title: 'Account information',
      child: Column(
        children: [
          ProfileInfoRow(
            icon: Icons.alternate_email_rounded,
            label: 'Account email',
            value: accountEmail,
          ),
          const ProfileRowDivider(),
          ProfileInfoRow(
            icon: Icons.calendar_month_outlined,
            label: 'Account created',
            value: creationDate,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () =>
                  context.pushNamed(RouteName.changePasswordPageName),
              icon: const Icon(Icons.lock_outline_rounded, size: 18),
              label: const Text('Change Password'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF2563EB),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
