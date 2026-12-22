import 'package:flutter/material.dart';
import 'package:lelequ/core/theme/app_colors.dart';

/// Smooth slide + fade page transition for employee screens.
class LeleQuPageRoute<T> extends PageRouteBuilder<T> {
  LeleQuPageRoute({required WidgetBuilder builder})
      : super(
          transitionDuration: const Duration(milliseconds: 240),
          reverseTransitionDuration: const Duration(milliseconds: 200),
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            return FadeTransition(
              opacity: Tween<double>(begin: 0.0, end: 1.0).animate(curved),
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.06, 0),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        );
}

/// Tactile press-scale wrapper for prototype-matched buttons and cards.
class LeleQuTapScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final BorderRadius? borderRadius;

  const LeleQuTapScale({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.965,
    this.borderRadius,
  });

  @override
  State<LeleQuTapScale> createState() => _LeleQuTapScaleState();
}

class _LeleQuTapScaleState extends State<LeleQuTapScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap != null
          ? (_) => setState(() => _pressed = true)
          : null,
      onTapUp: widget.onTap != null
          ? (_) => setState(() => _pressed = false)
          : null,
      onTapCancel: widget.onTap != null
          ? () => setState(() => _pressed = false)
          : null,
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

/// Smooth staggered fade + slide-up entrance animation matching prototype
/// `@keyframes fadeSlideUp`.
class LeleQuFadeSlide extends StatefulWidget {
  final Widget child;
  final int delayMs;
  final double offsetY;
  final Duration duration;

  const LeleQuFadeSlide({
    super.key,
    required this.child,
    this.delayMs = 0,
    this.offsetY = 10,
    this.duration = const Duration(milliseconds: 280),
  });

  @override
  State<LeleQuFadeSlide> createState() => _LeleQuFadeSlideState();
}

class _LeleQuFadeSlideState extends State<LeleQuFadeSlide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<double> _translateY;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    final curve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _opacity = Tween<double>(begin: 0, end: 1).animate(curve);
    _translateY = Tween<double>(begin: widget.offsetY, end: 0).animate(curve);

    if (widget.delayMs <= 0) {
      _controller.forward();
    } else {
      Future<void>.delayed(Duration(milliseconds: widget.delayMs), () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Opacity(
        opacity: _opacity.value,
        child: Transform.translate(
          offset: Offset(0, _translateY.value),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}

/// Sliding pill segmented tab bar matching prototype's rounded switcher.
class LeleQuSegmentedTabs extends StatelessWidget {
  final List<String> labels;
  final List<int>? badgeCounts;
  final int activeIndex;
  final ValueChanged<int> onChanged;

  const LeleQuSegmentedTabs({
    super.key,
    required this.labels,
    required this.activeIndex,
    required this.onChanged,
    this.badgeCounts,
  });

  @override
  Widget build(BuildContext context) {
    final count = labels.length;
    final alignX = count <= 1 ? 0.0 : -1.0 + (2.0 * activeIndex / (count - 1));

    return Container(
      height: 42,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F7F4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tabWidth = constraints.maxWidth / count;
          return Stack(
            children: [
              AnimatedAlign(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                alignment: Alignment(alignX, 0),
                child: Container(
                  width: tabWidth,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.primaryDarkGreen,
                    borderRadius: BorderRadius.circular(9),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1F064E3B),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: List.generate(count, (i) {
                  final selected = i == activeIndex;
                  final badge =
                      (badgeCounts != null && i < badgeCounts!.length)
                          ? badgeCounts![i]
                          : 0;
                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onChanged(i),
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 180),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: selected
                                      ? AppColors.white
                                      : AppColors.textSecondary,
                                ),
                                child: Text(
                                  labels[i],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            if (badge > 0) ...[
                              const SizedBox(width: 5),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? const Color(0xFFFBBF24)
                                      : AppColors.warningBackground,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '$badge',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: selected
                                        ? AppColors.textPrimary
                                        : AppColors.warningText,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Prototype-styled rounded button with smooth tap scale.
class LeleQuButton extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color backgroundColor;
  final Color? borderColor;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final List<BoxShadow>? boxShadow;

  const LeleQuButton({
    super.key,
    required this.child,
    this.onTap,
    required this.backgroundColor,
    this.borderColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
    this.borderRadius = 12,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    return LeleQuTapScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: padding,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(borderRadius),
          border: borderColor != null ? Border.all(color: borderColor!) : null,
          boxShadow: boxShadow,
        ),
        child: child,
      ),
    );
  }
}

/// Floating prototype-styled toast snackbar.
void showLeleQuToast(
  BuildContext context,
  String message, {
  bool isWarning = false,
  bool isError = false,
}) {
  final bg = isError
      ? const Color(0xFFDC2626)
      : isWarning
          ? const Color(0xFFD97706)
          : AppColors.primaryDarkGreen;
  final border = isError
      ? const Color(0xFFB91C1C)
      : isWarning
          ? const Color(0xFFB45309)
          : AppColors.accentGreen;

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        backgroundColor: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: border),
        ),
        content: Text(
          message,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColors.white,
          ),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
}
