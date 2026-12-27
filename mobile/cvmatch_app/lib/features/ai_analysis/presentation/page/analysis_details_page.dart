import 'package:cvmatch_app/features/ai_analysis/data/analysis_details.dart';
import 'package:cvmatch_app/features/ai_analysis/presentation/functions/ai_analysis_actions.dart';
import 'package:cvmatch_app/features/ai_analysis/presentation/widget/analysis_result_view.dart';
import 'package:flutter/material.dart';

class AnalysisDetailsPage extends StatefulWidget {
  /// Shows the result of an analysis that has just finished
  const AnalysisDetailsPage.result(AnalysisDetails this.result, {super.key})
    : analysisId = null;

  /// Loads and shows an analysis of the history
  const AnalysisDetailsPage.saved(int this.analysisId, {super.key})
    : result = null;

  final AnalysisDetails? result;
  final int? analysisId;

  @override
  State<AnalysisDetailsPage> createState() => _AnalysisDetailsPageState();
}

class _AnalysisDetailsPageState extends State<AnalysisDetailsPage> {
  static const _background = Color(0xFFF6F8FC);

  AnalysisDetails? _details;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _details = widget.result;
    if (_details == null) _load();
  }

  Future<void> _load() async {
    try {
      final details = await AiAnalysisActions.getDetails(widget.analysisId!);

      if (!mounted) return;
      setState(() => _details = details);
    } catch (e) {
      if (!mounted) return;
      setState(() => _hasError = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: Text(
          widget.result != null ? 'Analysis Result' : 'Analysis Details',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(top: false, child: _buildBody()),
    );
  }

  Widget _buildBody() {
    final details = _details;

    if (details != null) return AnalysisResultView(details: details);

    if (_hasError) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Unable to load this analysis.'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                setState(() => _hasError = false);
                _load();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return const Center(child: CircularProgressIndicator());
  }
}
