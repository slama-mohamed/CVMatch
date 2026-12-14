import 'package:flutter/material.dart';

enum HistoryFilterOption { all, excellent, good, needsImprovement }

extension HistoryFilterOptionLabel on HistoryFilterOption {
  String get label => switch (this) {
    HistoryFilterOption.all => 'All',
    HistoryFilterOption.excellent => 'Excellent',
    HistoryFilterOption.good => 'Good',
    HistoryFilterOption.needsImprovement => 'Needs Improvement',
  };
}

class HistoryFilter extends StatelessWidget {
  const HistoryFilter({
    super.key,
    required this.selectedFilter,
    required this.onSelected,
  });

  final HistoryFilterOption selectedFilter;
  final ValueChanged<HistoryFilterOption> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: HistoryFilterOption.values.map((filter) {
          final isSelected = filter == selectedFilter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(filter.label),
              selected: isSelected,
              showCheckmark: false,
              onSelected: (_) => onSelected(filter),
              labelStyle: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF64748B),
              ),
              backgroundColor: Colors.white,
              selectedColor: const Color(0xFF2563EB),
              side: BorderSide(
                color: isSelected
                    ? const Color(0xFF2563EB)
                    : const Color(0xFFE2E8F0),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
            ),
          );
        }).toList(),
      ),
    );
  }
}
