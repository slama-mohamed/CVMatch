import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import 'package:cvmatch_app/features/cvs/data/models/cv_model.dart';
import 'package:cvmatch_app/features/cvs/functions/cv_actions.dart';

const Color _blue = Color(0xFF2563EB);
const Color _background = Color(0xFFF7F9FC);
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

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('CV uploaded successfully!')),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isUploading = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Upload failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: _darkText,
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
                      '${snapshot.error}',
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
            return _buildEmptyState();
          }

          return RefreshIndicator(
            onRefresh: _refreshCvs,
            color: _blue,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  '${cvs.length} CV${cvs.length > 1 ? 's' : ''} saved',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _darkText,
                  ),
                ),
                const SizedBox(height: 16),
                ...cvs.map(_buildCvCard),
                const SizedBox(height: 80),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 85,
              height: 85,
              decoration: BoxDecoration(
                color: const Color(0xFFE9F0FF),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.description_outlined,
                color: _blue,
                size: 42,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'No CVs yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: _darkText,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Upload your first CV to start analyzing job offers.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _mutedText, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCvCard(CvModel cv) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8EDF5)),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFFE9F0FF),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(Icons.picture_as_pdf_outlined, color: _blue),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cv.fileName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _darkText,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  cv.uploadedAt != null
                      ? 'Uploaded ${cv.uploadedAt!.day}/${cv.uploadedAt!.month}/${cv.uploadedAt!.year}'
                      : 'Upload date unavailable',
                  style: const TextStyle(fontSize: 12, color: _mutedText),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
