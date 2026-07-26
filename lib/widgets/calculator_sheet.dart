import 'package:expend/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CalculatorSheetContent extends StatefulWidget {
  final double initialAmount;
  final Function(double) onConfirmed;
  final String? text;

  const CalculatorSheetContent({
    super.key,
    required this.initialAmount,
    required this.onConfirmed,
    this.text,
  });

  @override
  State<CalculatorSheetContent> createState() => _CalculatorSheetContentState();
}

class _CalculatorSheetContentState extends State<CalculatorSheetContent> {
  String expression = "";

  @override
  void initState() {
    super.initState();
    if (widget.initialAmount > 0) {
      expression = widget.initialAmount.toStringAsFixed(2);
      if (expression.endsWith('.00')) {
        expression = expression.substring(0, expression.length - 3);
      }
    }
  }

  void _onKeyPress(String val) {
    setState(() {
      if (expression == "0" && val != ".") {
        expression = val;
      } else {
        expression += val;
      }
    });
  }

  void _onAC() {
    setState(() {
      expression = "";
    });
  }

  void _onDEL() {
    if (expression.isNotEmpty) {
      setState(() {
        expression = expression.substring(0, expression.length - 1);
      });
    }
  }

  void _onEvaluate() {
    if (expression.isEmpty) return;
    try {
      final sanitized = expression.replaceAll('×', '*').replaceAll('÷', '/');
      final result = _evaluateSimpleExpr(sanitized);
      setState(() {
        expression = result.toStringAsFixed(2);
        if (expression.endsWith('.00')) {
          expression = expression.substring(0, expression.length - 3);
        }
      });
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid expression'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  double _evaluateSimpleExpr(String expr) {
    final double? parsed = double.tryParse(expr);
    if (parsed != null) return parsed;

    if (expr.contains('+')) {
      final parts = expr.split('+');
      double sum = 0;
      for (final p in parts) {
        sum += _evaluateSimpleExpr(p);
      }
      return sum;
    }
    if (expr.contains('-')) {
      final parts = expr.split('-');
      if (parts[0].isEmpty) {
        return -_evaluateSimpleExpr(parts[1]);
      }
      double diff = _evaluateSimpleExpr(parts[0]);
      for (int i = 1; i < parts.length; i++) {
        diff -= _evaluateSimpleExpr(parts[i]);
      }
      return diff;
    }
    if (expr.contains('*')) {
      final parts = expr.split('*');
      double prod = 1;
      for (final p in parts) {
        prod *= _evaluateSimpleExpr(p);
      }
      return prod;
    }
    if (expr.contains('/')) {
      final parts = expr.split('/');
      double div = _evaluateSimpleExpr(parts[0]);
      for (int i = 1; i < parts.length; i++) {
        div /= _evaluateSimpleExpr(parts[i]);
      }
      return div;
    }
    return 0.0;
  }

  void _onConfirm() {
    _onEvaluate();
    final parsed = double.tryParse(expression) ?? 0.0;
    widget.onConfirmed(parsed);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 14,
          bottom: MediaQuery.of(context).padding.bottom + 20,
        ),
        decoration: const BoxDecoration(
          color: AppColor.CARD_BACKGROUND_COLOR,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(2.5),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.text ?? 'Starting Balance',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.4),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          child: Text(
                            expression.isEmpty ? '₹0' : '₹$expression',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: expression));
                        HapticFeedback.lightImpact();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Copied to clipboard'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.copy_all_rounded,
                          color: Colors.white.withValues(alpha: 0.6),
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Column(
              children: [
                Row(
                  children: [
                    _btn('AC', isUtility: true, onClick: _onAC),
                    _btn(
                      '÷',
                      isOperator: true,
                      onClick: () => _onKeyPress('÷'),
                    ),
                    _btn(
                      '×',
                      isOperator: true,
                      onClick: () => _onKeyPress('×'),
                    ),
                    _btn('DEL', isUtility: true, onClick: _onDEL),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _btn('7', onClick: () => _onKeyPress('7')),
                    _btn('8', onClick: () => _onKeyPress('8')),
                    _btn('9', onClick: () => _onKeyPress('9')),
                    _btn(
                      '()',
                      isOperator: true,
                      onClick: () => _onKeyPress('('),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _btn('4', onClick: () => _onKeyPress('4')),
                    _btn('5', onClick: () => _onKeyPress('5')),
                    _btn('6', onClick: () => _onKeyPress('6')),
                    _btn(
                      '-',
                      isOperator: true,
                      onClick: () => _onKeyPress('-'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _btn('1', onClick: () => _onKeyPress('1')),
                    _btn('2', onClick: () => _onKeyPress('2')),
                    _btn('3', onClick: () => _onKeyPress('3')),
                    _btn(
                      '+',
                      isOperator: true,
                      onClick: () => _onKeyPress('+'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _btn('.', onClick: () => _onKeyPress('.')),
                    _btn('0', onClick: () => _onKeyPress('0')),
                    _btn('=', isOperator: true, onClick: _onEvaluate),
                    _confirmBtn(),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _btn(
    String label, {
    bool isOperator = false,
    bool isUtility = false,
    required VoidCallback onClick,
  }) {
    Color bg;
    Color fg;

    if (isOperator) {
      bg = const Color(0xFF2A2E3D);
      fg = const Color(0xFF4FA0F9);
    } else if (isUtility) {
      bg = Colors.white.withValues(alpha: 0.05);
      fg = const Color(0xFFFF7B52);
    } else {
      bg = Colors.white.withValues(alpha: 0.08);
      fg = Colors.white;
    }

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: Material(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              HapticFeedback.lightImpact();
              onClick();
            },
            child: Container(
              height: 56,
              alignment: Alignment.center,
              child: Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _confirmBtn() {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF4FA0F9), Color(0xFF1E293B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                HapticFeedback.mediumImpact();
                _onConfirm();
              },
              child: const Center(
                child: Icon(Icons.check_rounded, color: Colors.white, size: 24),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
