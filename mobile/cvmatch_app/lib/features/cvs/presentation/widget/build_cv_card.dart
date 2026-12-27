
import 'package:flutter/material.dart';
import 'package:cvmatch_app/features/cvs/data/models/cv_model.dart';

const Color _blue = Color(0xFF2563EB);
const Color _darkText = Color(0xFF172033);
const Color _mutedText = Color(0xFF718096);

class BuildCvCard extends StatelessWidget {
  final CvModel cv;

  const BuildCvCard({
    super.key,
    required this.cv,
  });

  @override
  Widget build(BuildContext context) {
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
            child: const Icon(
              Icons.picture_as_pdf_outlined,
              color: _blue,
            ),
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
                  style: const TextStyle(
                    fontSize: 12,
                    color: _mutedText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
