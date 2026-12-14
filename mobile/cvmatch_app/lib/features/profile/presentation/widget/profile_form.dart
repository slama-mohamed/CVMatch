import 'package:cvmatch_app/common/widgets/custom_bottom_navbar.dart';
import 'package:cvmatch_app/core/constants/route_name.dart';
import 'package:cvmatch_app/features/profile/presentation/widget/build_logout_button.dart';
import 'package:cvmatch_app/features/profile/presentation/widget/build_my_cv.dart';
import 'package:cvmatch_app/features/profile/presentation/widget/build_personal_information.dart';
import 'package:cvmatch_app/features/profile/presentation/widget/build_profile_header.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ProfileForm extends StatefulWidget {
  const ProfileForm({super.key});

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  static const _background = Color(0xFFF6F8FC);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,

      appBar: AppBar(
        title: const Text(
          'My Profile',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
      ),

      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const BuildProfileHeader(),
                  const SizedBox(height: 24),

                  const BuildPersonalInformation(),
                  const SizedBox(height: 20),

                  const BuildMyCv(),
                  const SizedBox(height: 24),

                  const BuildLogoutButton(),
                ],
              ),
            ),
          ),
        ),
      ),

      // Bottom navigation
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 2,
        onTap: (index) {
          if (index == 1) {
            context.goNamed(RouteName.historyPageName);
          } else if (index == 2) {
            context.goNamed(RouteName.profilePageName);
          }
        },
      ),
    );
  }
}
