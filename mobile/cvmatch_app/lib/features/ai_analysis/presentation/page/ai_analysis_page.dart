
import 'package:cvmatch_app/features/ai_analysis/presentation/functions/ai_analysis_actions.dart';
import 'package:flutter/material.dart';

import 'package:cvmatch_app/features/cvs/data/models/cv_model.dart';
import 'package:cvmatch_app/features/cvs/functions/cv_actions.dart';

class AiAnalysisPage extends StatefulWidget {
  const AiAnalysisPage({super.key});

  @override
  State<AiAnalysisPage> createState() => _AiAnalysisPageState();
}

class _AiAnalysisPageState extends State<AiAnalysisPage> {
  final TextEditingController jobTextController =
      TextEditingController();

  List<CvModel> cvs = [];

  int? selectedCvId;
  String selectedLanguage = 'en';

  bool isLoadingCvs = true;
  bool isAnalyzing = false;

  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadCvs();
  }

  // Load the user's CVs
  Future<void> loadCvs() async {
    setState(() {
      isLoadingCvs = true;
      errorMessage = null;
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
        errorMessage = e.toString();
      });
    }
  }

  // Launch AI analysis
  Future<void> analyzeCv() async {
    if (selectedCvId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a CV.'),
        ),
      );
      return;
    }

    final jobText = jobTextController.text.trim();

    if (jobText.length < 20) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Job description must contain at least 20 characters.',
          ),
        ),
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

      debugPrint('AI ANALYSIS RESULT: $result');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Analysis completed successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      debugPrint('AI ANALYSIS ERROR: $e');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Analysis failed: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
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
        title: const Text('AI CV Analysis'),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // Page introduction
            const Text(
              'Analyze your CV',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Compare your CV with a job offer using AI.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 28),

            // CV selection
            const Text(
              'Select your CV',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            if (isLoadingCvs)
              const Center(
                child: CircularProgressIndicator(),
              )

            else if (errorMessage != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Unable to load your CVs: $errorMessage',
                    style: const TextStyle(
                      color: Colors.red,
                    ),
                  ),

                  TextButton(
                    onPressed: loadCvs,
                    child: const Text('Retry'),
                  ),
                ],
              )

            else if (cvs.isEmpty)
              const Text(
                'No CV found. Please upload a CV first.',
                style: TextStyle(
                  color: Colors.grey,
                ),
              )

            else
              DropdownButtonFormField<int>(
                value: selectedCvId,

                decoration: InputDecoration(
                  hintText: 'Choose a CV',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),

                items: cvs.map((cv) {
                  return DropdownMenuItem<int>(
                    value: cv.id,
                    child: Text(
                      cv.fileName,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),

                onChanged: (value) {
                  setState(() {
                    selectedCvId = value;
                  });
                },
              ),

            const SizedBox(height: 24),

            // Job description
            const Text(
              'Job description',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: jobTextController,
              maxLines: 8,

              decoration: InputDecoration(
                hintText: 'Paste the job description here...',
                alignLabelWithHint: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Language selection
            const Text(
              'Analysis language',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              value: selectedLanguage,

              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),

              items: const [
                DropdownMenuItem(
                  value: 'en',
                  child: Text('English'),
                ),
                DropdownMenuItem(
                  value: 'fr',
                  child: Text('Français'),
                ),
              ],

              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedLanguage = value;
                  });
                }
              },
            ),

            const SizedBox(height: 32),

            // Analyze button
            SizedBox(
              width: double.infinity,
              height: 52,

              child: ElevatedButton(
                onPressed: isAnalyzing || isLoadingCvs || cvs.isEmpty
                    ? null
                    : analyzeCv,

                child: isAnalyzing
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Analyze my CV',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
