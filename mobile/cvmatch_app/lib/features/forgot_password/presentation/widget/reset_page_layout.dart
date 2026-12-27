import 'package:cvmatch_app/common/widgets/primary_button.dart';
import 'package:cvmatch_app/features/profile/presentation/widget/profile_section.dart';
import 'package:flutter/material.dart';

// Common layout of the two password recovery pages
class ResetPageLayout extends StatelessWidget {
  const ResetPageLayout({
    super.key,
    required this.title,
    required this.description,
    required this.fields,
    required this.buttonText,
    required this.isLoading,
    required this.onSubmit,
    this.footer,
  });

  static const _background = Color(0xFFF6F8FC);

  final String title;
  final String description;
  final List<Widget> fields;
  final String buttonText;
  final bool isLoading;
  final VoidCallback onSubmit;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProfileSectionCard(
                    title: 'Password recovery',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          description,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 20),
                        ...fields,
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    text: buttonText,
                    isLoading: isLoading,
                    onPressed: onSubmit,
                  ),
                  if (footer != null) ...[const SizedBox(height: 10), footer!],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
