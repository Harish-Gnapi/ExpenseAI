import 'package:flutter/material.dart';

/// Shared two-line title used by the reference's main task screens.
class FintechHeading extends StatelessWidget {
  const FintechHeading({
    super.key,
    required this.first,
    required this.second,
    this.trailing,
  });
  final String first;
  final String second;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                first,
                style: TextStyle(
                  fontSize: 42,
                  height: 1.03,
                  letterSpacing: -1.4,
                  fontWeight: FontWeight.w300,
                  color: cs.onSurface,
                ),
              ),
              Text(
                second,
                style: TextStyle(
                  fontSize: 42,
                  height: 1.03,
                  letterSpacing: -1.4,
                  fontWeight: FontWeight.w300,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? const Color(0xFF777777)
                      : cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}
