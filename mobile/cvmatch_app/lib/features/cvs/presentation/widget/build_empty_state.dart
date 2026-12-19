import 'package:flutter/material.dart';

const Color _blue = Color(0xFF2563EB);
const Color _darkText = Color(0xFF172033);
const Color _mutedText = Color(0xFF718096);

class BuildEmptyState extends StatelessWidget {
  const BuildEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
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
}