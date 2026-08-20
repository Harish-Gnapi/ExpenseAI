import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/constants.dart';

class BottomNav extends StatelessWidget {
  const BottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onAddTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onAddTap;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Semantics(
      container: true,
      label: 'Primary navigation',
      child: SizedBox(
        height: 86 + bottomInset,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 6, 12, bottomInset + 8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: dark
                      ? AppColors.surfaceCard.withValues(alpha: .82)
                      : Colors.white.withValues(alpha: .90),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: dark
                        ? AppColors.surfaceBorder.withValues(alpha: .92)
                        : AppColors.lightBorder,
                    width: .9,
                  ),
                ),
                child: Row(
                  children: [
                    _item(0, Icons.home_outlined, Icons.home_rounded, 'Home'),
                    _item(1, Icons.pie_chart_outline_rounded,
                        Icons.pie_chart_rounded, 'Insights'),
                    Expanded(
                      child: _AddAction(
                        selected: currentIndex == 2,
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          onAddTap();
                        },
                      ),
                    ),
                    _item(3, Icons.chat_bubble_outline_rounded,
                        Icons.chat_bubble_rounded, 'Coach'),
                    _item(4, Icons.track_changes_outlined,
                        Icons.track_changes_rounded, 'Goals'),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(
    int index,
    IconData icon,
    IconData selectedIcon,
    String label,
  ) {
    return Expanded(
      child: _NavItem(
        icon: currentIndex == index ? selectedIcon : icon,
        label: label,
        selected: currentIndex == index,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap(index);
        },
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final inactive = Theme.of(context).colorScheme.onSurfaceVariant;

    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: SizedBox.expand(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: selected ? 1.06 : 1,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                child: Icon(
                  icon,
                  size: 24,
                  color: selected ? AppColors.primaryStart : inactive,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  color: selected ? AppColors.primaryStart : inactive,
                  fontSize: 11,
                  height: 1,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddAction extends StatelessWidget {
  const _AddAction({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: 'Add expense',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: SizedBox.expand(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: AppColors.primaryStart,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.add_rounded,
                  color: AppColors.background,
                  size: 30,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Add',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 11,
                  height: 1,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
