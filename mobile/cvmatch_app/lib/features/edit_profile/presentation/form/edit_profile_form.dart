import 'package:cvmatch_app/core/constants/route_name.dart';
import 'package:cvmatch_app/core/network/dio_client.dart';
import 'package:cvmatch_app/core/utils/common_function.dart';
import 'package:cvmatch_app/features/edit_profile/presentation/widget/account_information_section.dart';
import 'package:cvmatch_app/features/edit_profile/presentation/widget/edit_profile_actions.dart';
import 'package:cvmatch_app/features/edit_profile/presentation/widget/edit_profile_avatar.dart';
import 'package:cvmatch_app/features/edit_profile/presentation/widget/edit_profile_field.dart';
import 'package:cvmatch_app/features/profile/data/models/user_profile_model.dart';
import 'package:cvmatch_app/features/profile/presentation/functions/user_profile_actions.dart';
import 'package:cvmatch_app/features/profile/presentation/widget/profile_section.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class EditProfileForm extends StatefulWidget {
  const EditProfileForm({super.key});

  @override
  State<EditProfileForm> createState() => _EditProfileFormState();
}

class _EditProfileFormState extends State<EditProfileForm> {
  static const _background = Color(0xFFF6F8FC);

  final _formKey = GlobalKey<FormState>();
  final _profileActions = UserProfileActions();

  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _locationController = TextEditingController();
  final _professionalTitleController = TextEditingController();

  int? _userId;

  List<String> _savedValues = [];

  bool _isLoading = true;
  bool _isSaving = false;
  bool _allowPop = false;
  bool _confirmingExit = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _professionalTitleController.dispose();
    super.dispose();
  }

  List<String> get _currentValues => [
    _fullNameController.text,
    _emailController.text,
    _phoneController.text,
    _locationController.text,
    _professionalTitleController.text,
  ];

  bool get _hasUnsavedChanges {
    if (_savedValues.isEmpty) return false;

    final currentValues = _currentValues;

    for (var index = 0; index < currentValues.length; index++) {
      if (currentValues[index] != _savedValues[index]) {
        return true;
      }
    }

    return false;
  }

  // Load profile from Spring Boot
  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final profile = await _profileActions.getProfile();

      if (!mounted) return;

      _userId = profile.userId;

      _fullNameController.text = profile.fullName;
      _emailController.text = profile.email;
      _phoneController.text = profile.phoneNumber ?? '';
      _locationController.text = profile.location ?? '';
      _professionalTitleController.text = profile.professionalTitle ?? '';

      setState(() {
        _savedValues = _currentValues;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      showMessage(context, errorMessage(e), isError: true);
    }
  }

  // Save profile to Spring Boot
  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    if (_userId == null) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final profile = UserProfileModel(
        userId: _userId!,
        fullName: _fullNameController.text.trim(),
        email: _emailController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        location: _locationController.text.trim(),
        professionalTitle: _professionalTitleController.text.trim(),
      );

      final updatedProfile = await _profileActions.saveProfile(profile);

      if (!mounted) return;

      final emailChanged = updatedProfile.email != _savedValues[1];

      setState(() {
        _userId = updatedProfile.userId;
        _fullNameController.text = updatedProfile.fullName;
        _emailController.text = updatedProfile.email;
        _phoneController.text = updatedProfile.phoneNumber ?? '';
        _locationController.text = updatedProfile.location ?? '';
        _professionalTitleController.text =
            updatedProfile.professionalTitle ?? '';

        _savedValues = _currentValues;
        _isSaving = false;
      });

      // The session belongs to the old email: a new login is needed
      if (emailChanged) {
        await DioClient.storage.delete(key: 'auth_token');

        if (!mounted) return;
        showMessage(context, 'Email updated. Please log in again.');
        context.goNamed(RouteName.loginPageName);
        return;
      }

      // Return to Profile after successful update
      showMessage(context, 'Profile updated successfully.');
      context.pop();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      showMessage(context, errorMessage(e), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: !_hasUnsavedChanges || _allowPop,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !_allowPop) {
          _handleCancel();
        }
      },
      child: Scaffold(
        backgroundColor: _background,
        appBar: AppBar(
          title: const Text(
            'Edit Profile',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          backgroundColor: _background,
          surfaceTintColor: Colors.transparent,
        ),
        body: SafeArea(top: false, child: _buildBody()),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_userId == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Unable to load your profile.'),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _loadProfile, child: const Text('Retry')),
          ],
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Form(
            key: _formKey,
            // Update canPop, to ask before losing the changes
            onChanged: () => setState(() {}),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const EditProfileAvatar(),
                const SizedBox(height: 20),
                _buildPersonalInformation(),
                const SizedBox(height: 20),
                AccountInformationSection(accountEmail: _emailController.text),
                const SizedBox(height: 24),
                EditProfileActions(
                  onSave: _isSaving ? () {} : _saveChanges,
                  onCancel: _handleCancel,
                ),
                if (_isSaving) ...[
                  const SizedBox(height: 12),
                  const Center(child: CircularProgressIndicator()),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPersonalInformation() {
    return ProfileSectionCard(
      title: 'Personal information',
      child: Column(
        children: [
          EditProfileField(
            controller: _fullNameController,
            label: 'Full Name',
            hintText: 'Enter your full name',
            icon: Icons.badge_outlined,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            validator: _validateFullName,
          ),
          const SizedBox(height: 16),
          EditProfileField(
            controller: _emailController,
            label: 'Email Address',
            hintText: 'Enter your email address',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: _validateEmail,
          ),
          const SizedBox(height: 16),
          EditProfileField(
            controller: _phoneController,
            label: 'Phone Number (optional)',
            hintText: 'Enter your phone number',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            validator: validateOptionalPhone,
          ),
          const SizedBox(height: 16),
          EditProfileField(
            controller: _locationController,
            label: 'Location (optional)',
            hintText: 'City, country',
            icon: Icons.location_on_outlined,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          EditProfileField(
            controller: _professionalTitleController,
            label: 'Professional Title (optional)',
            hintText: 'e.g. Software Engineering Student',
            icon: Icons.work_outline_rounded,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
          ),
        ],
      ),
    );
  }

  String? _validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your full name.';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid email address.';
    }

    return null;
  }

  Future<void> _handleCancel() async {
    if (_confirmingExit) return;

    if (!_hasUnsavedChanges) {
      context.pop();
      return;
    }

    _confirmingExit = true;

    final shouldDiscard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text(
          'You have unsaved changes. Are you sure you want to leave?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFB54747),
            ),
            child: const Text('Discard'),
          ),
        ],
      ),
    );

    _confirmingExit = false;

    if (shouldDiscard == true && mounted) {
      setState(() => _allowPop = true);
      context.pop();
    }
  }
}
