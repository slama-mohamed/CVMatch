
import 'package:flutter/material.dart';
import 'package:cvmatch_app/features/cvs/data/models/cv_model.dart';
import 'package:cvmatch_app/features/cvs/presentation/widget/build_cv_card.dart';

const Color _blue = Color(0xFF2563EB);
const Color _darkText = Color(0xFF172033);

class RefreshIndicatorWidget extends StatelessWidget {
  final List<CvModel> cvs;
  final Future<void> Function() onRefresh;

  const RefreshIndicatorWidget({
    super.key,
    required this.cvs,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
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
          ...cvs.map((cv) => BuildCvCard(cv: cv)),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}
