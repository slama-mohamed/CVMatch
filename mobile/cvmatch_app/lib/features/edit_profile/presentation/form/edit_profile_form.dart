import 'package:cvmatch_app/features/edit_profile/presentation/widget/account_information_section.dart';
import 'package:cvmatch_app/features/edit_profile/presentation/widget/edit_profile_actions.dart';
import 'package:cvmatch_app/features/edit_profile/presentation/widget/edit_profile_avatar.dart';
import 'package:cvmatch_app/features/edit_profile/presentation/widget/edit_profile_field.dart';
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
  static const _accountEmail = 'mohamed@example.com';

  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController(text: 'Mohamed Slama');
  final _emailController = TextEditingController(text: _accountEmail);
  final _phoneController = TextEditingController(text: '+216 20 000 000');
  final _locationController = TextEditingController(text: 'Tunis, Tunisia');
  final _professionalTitleController = TextEditingController(
    text: 'Software Engineering Student',
  );

  late List<String> _savedValues;
  bool _allowPop = false;
  bool _confirmingExit = false;

  @override
  void initState() {
    super.initState();
    _savedValues = _currentValues;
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
    final currentValues = _currentValues;
    for (var index = 0; index < currentValues.length; index++) {
      if (currentValues[index] != _savedValues[index]) return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: !_hasUnsavedChanges || _allowPop,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !_allowPop) _handleCancel();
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
        body: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const EditProfileAvatar(),
                      const SizedBox(height: 20),
                      _buildPersonalInformation(),
                      const SizedBox(height: 20),
                      AccountInformationSection(
                        accountEmail: _accountEmail,
                        creationDate: 'March 12, 2025',
                      ),
                      const SizedBox(height: 24),
                      EditProfileActions(
                        onSave: _saveChanges,
                        onCancel: _handleCancel,
                      ),
                    ],
                  ),
                ),
              ),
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
            onChanged: _onFieldChanged,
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
            onChanged: _onFieldChanged,
          ),
          const SizedBox(height: 16),
          EditProfileField(
            controller: _phoneController,
            label: 'Phone Number',
            hintText: 'Enter your phone number',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            validator: _validatePhone,
            onChanged: _onFieldChanged,
          ),
          const SizedBox(height: 16),
          EditProfileField(
            controller: _locationController,
            label: 'Location (optional)',
            hintText: 'City, country',
            icon: Icons.location_on_outlined,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            onChanged: _onFieldChanged,
          ),
          const SizedBox(height: 16),
          EditProfileField(
            controller: _professionalTitleController,
            label: 'Professional Title (optional)',
            hintText: 'e.g. Software Engineering Student',
            icon: Icons.work_outline_rounded,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            onChanged: _onFieldChanged,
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

  String? _validatePhone(String? value) {
    final phone = value?.trim() ?? '';
    final digits = RegExp(r'\d').allMatches(phone).length;
    if (!RegExp(r'^\+?[\d\s().-]+$').hasMatch(phone) ||
        digits < 7 ||
        digits > 15) {
      return 'Enter a valid phone number.';
    }
    return null;
  }

  void _onFieldChanged(String _) {
    setState(() {});
  }

  void _saveChanges() {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _savedValues = _currentValues;
    });
    _showTemporaryMessage('Profile updated successfully.');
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

  void _showTemporaryMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }
}
