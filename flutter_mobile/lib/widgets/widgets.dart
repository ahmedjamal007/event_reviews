/// Dashboard / form widgets: stat cards, the star-distribution bars, and a
/// simple chip selector used for the event-type and hall pickers.
library;

import 'package:flutter/material.dart';

import '../theme.dart';

class StatCard extends StatelessWidget {
  final String label;
  final String value;
  const StatCard({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(Spacing.xs),
        padding: const EdgeInsets.all(Spacing.md),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(Radii.lg),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.brand,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class StarBars extends StatelessWidget {
  final Map<String, int> distribution;
  const StarBars({super.key, required this.distribution});

  @override
  Widget build(BuildContext context) {
    final values = distribution.values;
    final max = [1, ...values].reduce((a, b) => a > b ? a : b);
    return Column(
      children: ['5', '4', '3', '2', '1'].map((star) {
        final count = distribution[star] ?? 0;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              SizedBox(
                width: 34,
                child: Text('$star ★',
                    style: const TextStyle(color: AppColors.muted)),
              ),
              Expanded(
                child: Container(
                  height: 12,
                  margin: const EdgeInsets.symmetric(horizontal: Spacing.sm),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(Radii.full),
                  ),
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: count / max,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.star,
                        borderRadius: BorderRadius.circular(Radii.full),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 30,
                child: Text('$count',
                    textAlign: TextAlign.left,
                    style: const TextStyle(color: AppColors.muted)),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class ChipOption<T> {
  final String label;
  final T value;
  const ChipOption(this.label, this.value);
}

class Chips<T> extends StatelessWidget {
  final List<ChipOption<T>> options;
  final T? value;
  final ValueChanged<T> onChange;

  const Chips({
    super.key,
    required this.options,
    required this.value,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((opt) {
        final active = opt.value == value;
        return GestureDetector(
          onTap: () => onChange(opt.value),
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: active ? AppColors.brand : Colors.transparent,
              border: Border.all(
                  color: active ? AppColors.brand : AppColors.border),
              borderRadius: BorderRadius.circular(Radii.full),
            ),
            child: Text(
              opt.label,
              style: TextStyle(
                color: active ? AppColors.white : AppColors.text,
                fontWeight: active ? FontWeight.w700 : FontWeight.normal,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class ReviewBadge extends StatelessWidget {
  final bool open;
  const ReviewBadge({super.key, required this.open});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: open ? const Color(0xFFDCFCE7) : const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(Radii.full),
      ),
      child: Text(
        open ? 'التقييم مفتوح' : 'مغلق',
        style: TextStyle(
          color: open ? const Color(0xFF166534) : AppColors.muted,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
