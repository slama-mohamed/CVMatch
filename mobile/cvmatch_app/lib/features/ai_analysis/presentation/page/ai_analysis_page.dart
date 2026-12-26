import 'package:cvmatch_app/features/ai_analysis/presentation/functions/ai_analysis_actions.dart';
import 'package:cvmatch_app/common/widgets/primary_button.dart';
import 'package:cvmatch_app/core/constants/route_name.dart';
import 'package:cvmatch_app/core/theme/app_colors.dart';
import 'package:cvmatch_app/core/utils/common_function.dart';
import 'package:cvmatch_app/features/ai_analysis/presentation/page/analysis_details_page.dart';
import 'package:cvmatch_app/features/profile/presentation/widget/profile_section.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:cvmatch_app/features/cvs/data/models/cv_model.dart';
import 'package:cvmatch_app/features/cvs/functions/cv_actions.dart';

class AiAnalysisPage extends StatefulWidget {
  const AiAnalysisPage({super.key});

  @override
  State<AiAnalysisPage> createState() => _AiAnalysisPageState();
}

class _AiAnalysisPageState extends State<AiAnalysisPage> {
  final TextEditingController jobTextController = TextEditingController();

  List<CvModel> cvs = [];

  int? selectedCvId;
  String selectedLanguage = 'en';

  bool isLoadingCvs = true;
  bool isAnalyzing = false;

  String? errorText;

  @override
  void initState() {
    super.initState();
    loadCvs();
  }

  // Load the user's CVs
  Future<void> loadCvs() async {
    setState(() {
      isLoadingCvs = true;
      errorText = null;
    });

    try {
      final result = await CvActions.getMyCvs();

      if (!mounted) return;

      setState(() {
        cvs = result;
        isLoadingCvs = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingCvs = false;
        errorText = errorMessage(e);
      });
    }
  }

  // Let the user add a CV, then reload the list
  Future<void> openMyCvs() async {
    await context.pushNamed(RouteName.myCvsPage);

    if (mounted) await loadCvs();
  }

  // Launch AI analysis
  Future<void> analyzeCv() async {
    if (selectedCvId == null) {
      showMessage(context, 'Please select a CV.', isError: true);
      return;
    }

    final jobText = jobTextController.text.trim();

    if (jobText.length < 20) {
      showMessage(
        context,
        'Job description must contain at least 20 characters.',
        isError: true,
      );
      return;
    }

    setState(() {
      isAnalyzing = true;
    });

    try {
      final result = await AiAnalysisActions.analyze(
        cvId: selectedCvId!,
        jobText: jobText,
        language: selectedLanguage,
        useLlm: false,
      );

      if (!mounted) return;

      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => AnalysisDetailsPage.result(result),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      showMessage(
        context,
        'The analysis failed. Check your connection and that your CV is '
        'a readable PDF, then try again.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          isAnalyzing = false;
        });
      }
    }
  }

  @override
  void dispose() {
    jobTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'AI CV Analysis',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Compare your CV with a job offer using AI.',
                    style: TextStyle(fontSize: 14, color: AppColors.mutedText),
                  ),
                  const SizedBox(height: 20),
                  ProfileSectionCard(
                    title: 'Select your CV',
                    child: _buildCvSelection(),
                  ),
                  const SizedBox(height: 16),
                  ProfileSectionCard(
                    title: 'Job description',
                    child: TextField(
                      controller: jobTextController,
                      minLines: 6,
                      maxLines: 12,
                      decoration: const InputDecoration(
                        hintText: 'Paste the job description here...',
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ProfileSectionCard(
                    title: 'Analysis language',
                    child: DropdownButtonFormField<String>(
                      value: selectedLanguage,
                      items: const [
                        DropdownMenuItem(value: 'en', child: Text('English')),
                        DropdownMenuItem(value: 'fr', child: Text('Français')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => selectedLanguage = value);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    text: 'Analyze my CV',
                    isLoading: isAnalyzing,
                    onPressed: isLoadingCvs || cvs.isEmpty ? null : analyzeCv,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // The list of CVs, or a loading / error / empty message
  Widget _buildCvSelection() {
    if (isLoadingCvs) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorText != null) {
      return Column(
        children: [
          Text(errorText!, style: const TextStyle(color: AppColors.error)),
          TextButton(onPressed: loadCvs, child: const Text('Retry')),
        ],
      );
    }

    if (cvs.isEmpty) {
      return Column(
        children: [
          const Text(
            'No CV found. Please upload a CV first.',
            style: TextStyle(color: AppColors.mutedText),
          ),
          TextButton(onPressed: openMyCvs, child: const Text('Add a CV')),
        ],
      );
    }

    return DropdownButtonFormField<int>(
      value: selectedCvId,
      isExpanded: true,
      decoration: const InputDecoration(hintText: 'Choose a CV'),
      items: [
        for (final cv in cvs)
          DropdownMenuItem<int>(
            value: cv.id,
            child: Text(cv.fileName, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (value) => setState(() => selectedCvId = value),
    );
  }
}
