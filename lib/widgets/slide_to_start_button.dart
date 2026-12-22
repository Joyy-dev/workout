import 'package:flutter/material.dart';
import 'package:flutter/services.dart';


class SlideToStartButton extends StatefulWidget {
  final Future<void> Function() onSlideComplete;

  const SlideToStartButton({super.key, required this.onSlideComplete});

  @override
  State<SlideToStartButton> createState() => _SlideToStartButtonState();
}

class _SlideToStartButtonState extends State<SlideToStartButton> with SingleTickerProviderStateMixin{
  static const double _horizontalPadding = 10.0;
  static const double _handleSize = 44.0;
  static const double _height = 64.0;
  static const double _completionThreshold = 0.8;

  late final AnimationController _resetController;
  Animation<double>? _resetAnimation;
  double _dragPosition = 0.0;
  bool _isCompleted = false;

  @override
  void initState() {
    super.initState();
    _resetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _resetController.addListener(() {
      if (_resetAnimation != null) {
        setState(() {
          _dragPosition = _resetAnimation!.value;
        });
      }
    });
  }

  @override
  void dispose() {
    _resetController.dispose();
    super.dispose();
  }

  void _animateTo(double target) {
    _resetAnimation = Tween<double>(
      begin: _dragPosition,
      end: target,
    ).animate(CurvedAnimation(parent: _resetController, curve: Curves.easeOut));
    _resetController.forward(from: 0.0);
  }

  Future<void> _handleDragEnd(double maxDrag) async {
    if (_isCompleted || maxDrag <= 0) return;

    final progress = (_dragPosition / maxDrag).clamp(0.0, 1.0);
    if (progress >= _completionThreshold) {
      setState(() {
        _isCompleted = true;
        _dragPosition = maxDrag;
      });
      HapticFeedback.mediumImpact();
      await widget.onSlideComplete();
      if (mounted) {
        setState(() {
          _isCompleted = false;
          _dragPosition = 0.0;
        });
      }
    } else {
      _animateTo(0.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
      height: _height,
      decoration: BoxDecoration(
        color: const Color(0xFF12005F),
        borderRadius: BorderRadius.circular(50),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxDrag =
              (constraints.maxWidth - (_horizontalPadding * 2) - _handleSize)
                  .clamp(0.0, double.infinity);
          final progress =
              maxDrag > 0 ? (_dragPosition / maxDrag).clamp(0.0, 1.0) : 0.0;
          final labelOpacity = (1.0 - progress * 1.6).clamp(0.0, 1.0);
          final arrowOpacity = (1.0 - progress * 0.7).clamp(0.3, 1.0);

          return SizedBox(
            width: constraints.maxWidth,
            height: _height,
            child: Stack(
              alignment: Alignment.center,
              children: [
              // Subtle trailing fill behind the dragged icon
              Positioned(
                left: _horizontalPadding,
                top: (_height - _handleSize) / 2,
                child: Container(
                  width: _handleSize + _dragPosition,
                  height: _handleSize,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12 * progress),
                    borderRadius: BorderRadius.circular(50),
                  ),
                ),
              ),
              // Center label
              IgnorePointer(
                child: Opacity(
                  opacity: labelOpacity,
                  child: const Text(
                    'Get Started',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              // Target double-arrow icon on the right
              Positioned(
                right: _horizontalPadding + 4,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: arrowOpacity,
                    child: const Icon(
                      Icons.double_arrow,
                      color: Colors.white,
                      size: 35,
                    ),
                  ),
                ),
              ),
              // Draggable check_circle handle
              Positioned(
                left: _horizontalPadding + _dragPosition,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragStart: (_) {
                    if (_resetController.isAnimating) {
                      _resetController.stop();
                    }
                  },
                  onHorizontalDragUpdate: (details) {
                    if (_isCompleted) return;
                    setState(() {
                      _dragPosition =
                          (_dragPosition + details.delta.dx).clamp(0.0, maxDrag);
                    });
                  },
                  onHorizontalDragEnd: (_) => _handleDragEnd(maxDrag),
                  onHorizontalDragCancel: () {
                    if (!_isCompleted) {
                      _animateTo(0.0);
                    }
                  },
                  child: const SizedBox(
                    width: _handleSize,
                    height: _handleSize,
                    child: Center(
                      child: Icon(
                        Icons.check_circle,
                        color: Colors.white,
                        size: 40,
                      ),
                    ),
                  ),
                ),
              ),
            ],
            ),
          );
        },
      ),
    );
  }
}