import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../utils/constants.dart';

/// Reusable shimmer placeholder box.
class ShimmerBox extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;

  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? AppColors.surfaceCard : const Color(0xFFE4E8F0);
    final highlight =
        isDark ? AppColors.surfaceHigh : const Color(0xFFF4F6FA);

    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: base,
          borderRadius: borderRadius ?? BorderRadius.circular(12),
        ),
      ),
    );
  }
}

/// Shimmer for the home hero card.
class HeroCardShimmer extends StatelessWidget {
  const HeroCardShimmer({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
        child: ShimmerBox(
            width: double.infinity,
            height: 186,
            borderRadius: BorderRadius.circular(28)),
      );
}

/// Shimmer for a list of expense card rows.
class ExpenseListShimmer extends StatelessWidget {
  final int count;
  const ExpenseListShimmer({super.key, this.count = 4});

  @override
  Widget build(BuildContext context) => Column(
        children: List.generate(
          count,
          (i) => Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: ShimmerBox(
                width: double.infinity,
                height: 64,
                borderRadius: BorderRadius.circular(16)),
          ),
        ),
      );
}

/// Shimmer for AI insight cards.
class InsightsShimmer extends StatelessWidget {
  const InsightsShimmer({super.key});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: ShimmerBox(
                width: double.infinity,
                height: 78,
                borderRadius: BorderRadius.circular(16)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: ShimmerBox(
                width: double.infinity,
                height: 78,
                borderRadius: BorderRadius.circular(16)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: ShimmerBox(
                width: double.infinity,
                height: 78,
                borderRadius: BorderRadius.circular(16)),
          ),
        ],
      );
}

/// Shimmer for small stat boxes.
class StatBoxShimmer extends StatelessWidget {
  const StatBoxShimmer({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
        child: Row(
          children: List.generate(
            3,
            (i) => Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i < 2 ? 10 : 0),
                child: ShimmerBox(
                    width: double.infinity,
                    height: 56,
                    borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ),
      );
}
