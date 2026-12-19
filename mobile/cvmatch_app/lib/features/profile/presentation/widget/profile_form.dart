import 'package:cvmatch_app/common/widgets/custom_bottom_navbar.dart';
import 'package:cvmatch_app/core/constants/route_name.dart';
import 'package:cvmatch_app/features/profile/presentation/widget/build_logout_button.dart';
import 'package:cvmatch_app/features/profile/presentation/widget/build_my_cv.dart';
import 'package:cvmatch_app/features/profile/presentation/widget/build_personal_information.dart';
import 'package:cvmatch_app/features/profile/presentation/widget/build_profile_header.dart';
import 'package:cvmatch_app/features/profile/presentation/functions/user_profile_actions.dart';
import 'package:cvmatch_app/features/profile/data/models/user_profile_model.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ProfileForm extends StatefulWidget {
  const ProfileForm({super.key});

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  static const _background = Color(0xFFF6F8FC);

  final UserProfileActions _profileActions = UserProfileActions();

  UserProfileModel? _profile;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _editProfile() async {
    await context.pushNamed(RouteName.editProfilePageName);

    if (!mounted) return;

    await _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await _profileActions.getProfile();

      if (!mounted) return;

      setState(() {
        _profile = profile;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = 'Unable to load your profile.';
      });
    }
  }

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
            child: _buildBody(),
          ),
        ),
      ),

      bottomNavigationBar: CustomBottomNavBar(currentIndex: 2),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_errorMessage!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _isLoading = true;
                });
                _loadProfile();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    final profile = _profile!;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BuildProfileHeader(
            fullName: profile.fullName,
            email: profile.email,
            professionalTitle: profile.professionalTitle,
            onEdit: _editProfile,
          ),
          const SizedBox(height: 24),

          BuildPersonalInformation(
            fullName: profile.fullName,
            email: profile.email,
            phoneNumber: profile.phoneNumber ?? '',
            location: profile.location ?? '',
          ),
          const SizedBox(height: 20),

          const BuildMyCv(),
          const SizedBox(height: 24),

          const BuildLogoutButton(),
        ],
      ),
    );
  }
}
