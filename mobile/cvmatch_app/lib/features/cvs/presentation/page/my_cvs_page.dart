import 'package:cvmatch_app/core/utils/common_function.dart';
import 'package:cvmatch_app/features/cvs/presentation/widget/build_empty_state.dart';
import 'package:cvmatch_app/features/cvs/presentation/widget/refresh_indicator.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import 'package:cvmatch_app/features/cvs/data/models/cv_model.dart';
import 'package:cvmatch_app/features/cvs/functions/cv_actions.dart';

const Color _blue = Color(0xFF2563EB);
const Color _darkText = Color(0xFF172033);
const Color _mutedText = Color(0xFF718096);

class MyCvsPage extends StatefulWidget {
  const MyCvsPage({super.key});

  @override
  State<MyCvsPage> createState() => _MyCvsPageState();
}

class _MyCvsPageState extends State<MyCvsPage> {
  late Future<List<CvModel>> _cvsFuture;

  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _loadCvs();
  }

  void _loadCvs() {
    _cvsFuture = CvActions.getMyCvs();
  }

  Future<void> _refreshCvs() async {
    setState(() {
      _loadCvs();
    });

    await _cvsFuture;
  }

  // Pick and upload a PDF CV
  Future<void> _pickAndUploadCv() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) {
        return;
      }

      final file = result.files.first;

      // Check file size (10 MB maximum)
      if (file.size > 10 * 1024 * 1024) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('File size must not exceed 10 MB.')),
        );
        return;
      }

      // Check file path
      if (file.path == null) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to access the selected file.')),
        );
        return;
      }

      setState(() {
        _isUploading = true;
      });

      await CvActions.uploadCv(file);

      if (!mounted) return;

      setState(() {
        _isUploading = false;
        _loadCvs();
      });

      showMessage(context, 'CV uploaded successfully!');
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isUploading = false;
      });

      showMessage(context, errorMessage(e), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My CVs',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),

      // Upload button
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isUploading ? null : _pickAndUploadCv,
        backgroundColor: _blue,
        foregroundColor: Colors.white,
        icon: _isUploading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Icon(Icons.add),
        label: Text(_isUploading ? 'Uploading...' : 'Add a CV'),
      ),

      body: FutureBuilder<List<CvModel>>(
        future: _cvsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: _blue));
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Unable to load your CVs',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: _darkText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      errorMessage(snapshot.error!),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: _mutedText),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(_loadCvs);
                      },
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final cvs = snapshot.data ?? [];

          if (cvs.isEmpty) {
            return const BuildEmptyState();
          }

          return RefreshIndicatorWidget(cvs: cvs, onRefresh: _refreshCvs);
        },
      ),
    );
  }
}
