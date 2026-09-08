import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Compact floating dock with a moving selection lens and tactile press motion.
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
    final dark = Theme.of(context).brightness == Brightness.dark;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 360);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 330),
            child: SizedBox(
              height: 72,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(48),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: dark
                            ? const [
                                Color(0x663E3E48),
                                Color(0x28262630),
                                Color(0x40332B46),
                              ]
                            : const [Color(0xB3FFFFFF), Color(0x66E7E4EC)],
                      ),
                      borderRadius: BorderRadius.circular(48),
                      border: Border.all(
                        color: dark
                            ? const Color(0x66FFFFFF)
                            : const Color(0xCCFFFFFF),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(5),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final slot = constraints.maxWidth / 5;
                          return Stack(
                            children: [
                              Row(
                                children: List.generate(
                                  5,
                                  (_) => Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(1),
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: dark
                                              ? const Color(0xE6282828)
                                              : const Color(0xB3D8D8DF),
                                        ),
                                        child: const SizedBox.expand(),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              AnimatedPositioned(
                                duration: duration,
                                curve: Curves.easeOutCubic,
                                left: currentIndex * slot,
                                top: 0,
                                bottom: 0,
                                width: slot,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: dark
                                        ? const Color(0x38FFFFFF)
                                        : const Color(0xFF55555D),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: dark
                                          ? const Color(0x66FFFFFF)
                                          : const Color(0xFFD2CADF),
                                    ),
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  _button(
                                    context,
                                    0,
                                    _DockGlyph.home,
                                    'Home',
                                    duration,
                                  ),
                                  _button(
                                    context,
                                    1,
                                    _DockGlyph.activity,
                                    'Activity',
                                    duration,
                                  ),
                                  Expanded(
                                    child: _DockPress(
                                      label: 'Add expense',
                                      onTap: onAddTap,
                                      child: Container(
                                        margin: const EdgeInsets.all(1),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: const LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              Color(0xFFE6D8FF),
                                              Color(0xFFAF72FF),
                                              Color(0xFF7625EF),
                                            ],
                                            stops: [0, .4, 1],
                                          ),
                                          border: Border.all(
                                            color: const Color(0xFFC49CFF),
                                            width: 1.4,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(
                                                0xFF8B3DFF,
                                              ).withValues(alpha: .25),
                                              blurRadius: 12,
                                              offset: const Offset(0, 3),
                                            ),
                                          ],
                                        ),
                                        child: const Center(
                                          child: Icon(
                                            Icons.add_rounded,
                                            size: 32,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  _button(
                                    context,
                                    3,
                                    _DockGlyph.groups,
                                    'Groups',
                                    duration,
                                  ),
                                  _button(
                                    context,
                                    4,
                                    _DockGlyph.goals,
                                    'Goals',
                                    duration,
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _button(
    BuildContext context,
    int index,
    _DockGlyph icon,
    String label,
    Duration duration,
  ) {
    final selected = currentIndex == index;
    return Expanded(
      child: Semantics(
        selected: selected,
        child: _DockPress(
          label: label,
          onTap: () => onTap(index),
          child: AnimatedScale(
            duration: duration,
            curve: Curves.easeOutBack,
            scale: selected ? 1.08 : 1,
            child: Center(
              child: TweenAnimationBuilder<Color?>(
                tween: ColorTween(
                  end: selected
                      ? Colors.white
                      : Theme.of(context).brightness == Brightness.dark
                      ? const Color(0xFF969696)
                      : const Color(0xFF62626B),
                ),
                duration: duration,
                builder: (context, color, _) => CustomPaint(
                  size: const Size(27, 27),
                  painter: _DockIconPainter(icon, color ?? Colors.white),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _DockGlyph { home, activity, groups, goals }

/// Reference silhouettes drawn as vectors so every icon shares the same stroke.
class _DockIconPainter extends CustomPainter {
  const _DockIconPainter(this.glyph, this.color);
  final _DockGlyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 28, size.height / 28);
    final ink = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    switch (glyph) {
      case _DockGlyph.home:
        final home = Path()
          ..moveTo(12, 3.6)
          ..quadraticBezierTo(14, 2.4, 16, 3.6)
          ..lineTo(24, 8.6)
          ..quadraticBezierTo(25.5, 9.6, 25, 11.7)
          ..lineTo(23.4, 21.5)
          ..quadraticBezierTo(23, 24, 20.4, 24)
          ..lineTo(7.6, 24)
          ..quadraticBezierTo(5, 24, 4.6, 21.5)
          ..lineTo(3, 11.7)
          ..quadraticBezierTo(2.5, 9.6, 4, 8.6)
          ..close();
        final door = Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(13, 16.5, 2, 4.5),
              const Radius.circular(1),
            ),
          );
        canvas.drawPath(
          Path.combine(PathOperation.difference, home, door),
          Paint()..color = color,
        );
      case _DockGlyph.activity:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(5, 2, 18, 24),
            const Radius.circular(3),
          ),
          ink,
        );
        for (final y in [8.0, 14.0, 20.0]) {
          canvas.drawCircle(Offset(9, y), .8, Paint()..color = color);
          canvas.drawLine(Offset(13, y), Offset(19, y), ink);
        }
      case _DockGlyph.groups:
        canvas.drawCircle(const Offset(11, 9), 4, ink);
        canvas.drawPath(
          Path()
            ..moveTo(3, 24)
            ..lineTo(3, 21)
            ..quadraticBezierTo(3, 16, 11, 16)
            ..quadraticBezierTo(19, 16, 19, 21)
            ..lineTo(19, 24)
            ..close(),
          ink,
        );
        canvas.drawPath(
          Path()
            ..moveTo(19, 5)
            ..cubicTo(25, 5, 25, 13, 19, 13)
            ..moveTo(22, 17)
            ..quadraticBezierTo(27, 18, 26, 24),
          ink,
        );
      case _DockGlyph.goals:
        canvas.drawCircle(const Offset(14, 14), 11, ink);
        canvas.drawCircle(const Offset(14, 14), 6, ink);
        canvas.drawCircle(const Offset(14, 14), 1.5, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _DockIconPainter oldDelegate) =>
      oldDelegate.glyph != glyph || oldDelegate.color != color;
}

class _DockPress extends StatefulWidget {
  const _DockPress({
    required this.label,
    required this.onTap,
    required this.child,
  });
  final String label;
  final VoidCallback onTap;
  final Widget child;
  @override
  State<_DockPress> createState() => _DockPressState();
}

class _DockPressState extends State<_DockPress> {
  bool pressed = false;
  @override
  Widget build(BuildContext context) => Tooltip(
    message: widget.label,
    child: Semantics(
      button: true,
      label: widget.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: const CircleBorder(),
          onHighlightChanged: (value) => setState(() => pressed = value),
          onTap: () {
            HapticFeedback.selectionClick();
            widget.onTap();
          },
          child: AnimatedScale(
            scale: pressed ? .88 : 1,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 160),
            curve: Curves.easeOutCubic,
            child: SizedBox.expand(child: widget.child),
          ),
        ),
      ),
    ),
  );
}
