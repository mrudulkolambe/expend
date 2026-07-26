import 'package:flutter/material.dart';

class AnimatedAmountText extends StatefulWidget {
  final String amount;
  final double fontSize;
  final FontWeight fontWeight;
  final double letterSpacing;
  final Color baseColor;
  final Color? decimalColor;
  final Duration duration;

  const AnimatedAmountText({
    super.key,
    required this.amount,
    this.fontSize = 24,
    this.fontWeight = FontWeight.w600,
    this.letterSpacing = -0.5,
    this.baseColor = Colors.white,
    this.decimalColor,
    this.duration = const Duration(milliseconds: 800),
  });

  @override
  State<AnimatedAmountText> createState() => _AnimatedAmountTextState();
}

class _AnimatedAmountTextState extends State<AnimatedAmountText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  String _oldAmount = '';
  String _newAmount = '';

  @override
  void initState() {
    super.initState();
    _newAmount = widget.amount;
    _oldAmount = '';
    _ctrl = AnimationController(vsync: this, duration: widget.duration);

    Future.delayed(const Duration(milliseconds: 50), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void didUpdateWidget(AnimatedAmountText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.amount != widget.amount) {
      setState(() {
        _oldAmount = oldWidget.amount;
        _newAmount = widget.amount;
      });
      _ctrl
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  bool _isDigit(String c) {
    if (c.isEmpty) return false;
    final code = c.codeUnitAt(0);
    return code >= 48 && code <= 57;
  }

  @override
  Widget build(BuildContext context) {
    final chars = _newAmount.split('');
    final oldChars = _oldAmount.isNotEmpty ? _oldAmount.split('') : <String>[];
    final dotIdx = _newAmount.indexOf('.');

    final totalDigits = chars.where(_isDigit).length.clamp(1, 999).toInt();

    int digitOrder = 0;
    final List<Widget> charWidgets = [];

    for (int i = 0; i < chars.length; i++) {
      final char = chars[i];
      final bool isDecimal = dotIdx >= 0 && i > dotIdx;

      final Color color = isDecimal
          ? (widget.decimalColor ?? widget.baseColor.withValues(alpha: 0.45))
          : widget.baseColor;

      final TextStyle style = TextStyle(
        color: color,
        fontSize: widget.fontSize,
        fontWeight: widget.fontWeight,
        height: 1.1,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

      String? oldChar;
      if (i < oldChars.length) {
        oldChar = oldChars[i];
      }

      if (_isDigit(char)) {
        String startDigit = char;
        String targetDigit = char;

        if (oldChar != null && _isDigit(oldChar)) {
          startDigit = oldChar;
          targetDigit = char;
        } else {
          final t = int.parse(char);
          startDigit = ((t + 3) % 10).toString();
          targetDigit = char;
        }

        final bool shouldAnimate = startDigit != targetDigit;

        final int order = digitOrder++;
        final double tStart = (order / totalDigits) * 0.35;
        final double tEnd = (tStart + 0.65).clamp(0.0, 1.0);

        final anim = shouldAnimate
            ? CurvedAnimation(
                parent: _ctrl,
                curve: Interval(
                  tStart.clamp(0.0, 0.8),
                  tEnd,
                  curve: Curves.easeOutCubic,
                ),
              )
            : const AlwaysStoppedAnimation<double>(1.0);

        charWidgets.add(
          _DigitSlot(
            startDigit: startDigit,
            targetDigit: targetDigit,
            animation: anim,
            style: style,
          ),
        );
      } else {
        final bool shouldFade = oldChar != char;
        if (shouldFade) {
          charWidgets.add(
            FadeTransition(
              opacity: CurvedAnimation(
                parent: _ctrl,
                curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
              ),
              child: Text(char, style: style),
            ),
          );
        } else {
          charWidgets.add(Text(char, style: style));
        }
      }
    }

    final double letterSpacing = widget.letterSpacing;
    if (letterSpacing < 0) {
      final double totalShift = (charWidgets.length - 1) * letterSpacing;
      return Transform.translate(
        offset: Offset(-totalShift / 2, 0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            for (int i = 0; i < charWidgets.length; i++)
              Transform.translate(
                offset: Offset(i * letterSpacing, 0),
                child: charWidgets[i],
              ),
          ],
        ),
      );
    } else {
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          for (int i = 0; i < charWidgets.length; i++)
            Padding(
              padding: EdgeInsets.only(
                right: i < charWidgets.length - 1 ? letterSpacing : 0,
              ),
              child: charWidgets[i],
            ),
        ],
      );
    }
  }
}

class _DigitSlot extends StatelessWidget {
  final String startDigit;
  final String targetDigit;
  final Animation<double> animation;
  final TextStyle style;

  const _DigitSlot({
    required this.startDigit,
    required this.targetDigit,
    required this.animation,
    required this.style,
  });

  List<String> _buildPath() {
    if (startDigit == targetDigit) {
      return [targetDigit];
    }
    final s = int.parse(startDigit);
    final t = int.parse(targetDigit);

    final path = <String>[];
    int cur = s;
    int guard = 0;
    while (cur != t && guard++ < 12) {
      path.add(cur.toString());
      cur = (cur - 1 + 10) % 10;
    }
    path.add(t.toString());
    return path;
  }

  @override
  Widget build(BuildContext context) {
    final path = _buildPath();
    final double cellH = (style.fontSize ?? 24) * (style.height ?? 1.1);

    if (path.length == 1) {
      return SizedBox(
        height: cellH,
        child: Align(
          alignment: Alignment.center,
          child: Text(targetDigit, style: style),
        ),
      );
    }

    return AnimatedBuilder(
      animation: animation,
      builder: (_, _) {
        final double step = animation.value * (path.length - 1);
        final int lower = step.floor().clamp(0, path.length - 1);
        final int upper = (lower + 1).clamp(0, path.length - 1);
        final double frac = step - lower;

        return SizedBox(
          height: cellH,
          child: ClipRect(
            child: Stack(
              children: [
                Visibility(
                  visible: false,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: Stack(
                    children: [
                      Text(path[lower], style: style),
                      Text(path[upper], style: style),
                    ],
                  ),
                ),
                Positioned(
                  top: -frac * cellH,
                  left: 0,
                  right: 0,
                  height: cellH,
                  child: Align(
                    alignment: Alignment.center,
                    child: Text(path[lower], style: style),
                  ),
                ),
                Positioned(
                  top: (1 - frac) * cellH,
                  left: 0,
                  right: 0,
                  height: cellH,
                  child: Align(
                    alignment: Alignment.center,
                    child: Text(path[upper], style: style),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
