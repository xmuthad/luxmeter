import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class LuxGauge extends StatefulWidget {
  final double value;
  final double minValue;
  final double maxValue;
  final double size;

  const LuxGauge({
    super.key,
    required this.value,
    this.minValue = 0,
    this.maxValue = 100000,
    this.size = 320,
  });

  @override
  State<LuxGauge> createState() => _LuxGaugeState();
}

class _LuxGaugeState extends State<LuxGauge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  double _previousValue = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: widget.value,
      end: widget.value,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));
  }

  @override
  void didUpdateWidget(LuxGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _previousValue = oldWidget.value;
      _animation = Tween<double>(
        begin: _previousValue,
        end: widget.value,
      ).animate(CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ));
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = AppColors.getLuxColor(widget.value);

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final animatedValue = _animation.value;
        final percentage =
            ((animatedValue - widget.minValue) / (widget.maxValue - widget.minValue))
                .clamp(0.0, 1.0);

        return Container(
          width: widget.size,
          height: widget.size * 0.65,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
          ),
          child: CustomPaint(
            painter: _GaugePainter(
              percentage: percentage,
              color: color,
              value: animatedValue,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 40),
                  // 数值显示
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: _previousValue, end: widget.value),
                    duration: const Duration(milliseconds: 400),
                    builder: (context, value, child) {
                      return ShaderMask(
                        shaderCallback: (bounds) {
                          return LinearGradient(
                            colors: [
                              color,
                              color.withValues(alpha: 0.7),
                            ],
                          ).createShader(bounds);
                        },
                        child: Text(
                          _formatValue(value),
                          style: TextStyle(
                            fontSize: widget.size * 0.22,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            fontFamily: 'Roboto Mono',
                            letterSpacing: -2,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 4),
                  // 单位
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'lux',
                      style: TextStyle(
                        fontSize: widget.size * 0.06,
                        fontWeight: FontWeight.w600,
                        color: color,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _formatValue(double value) {
    if (value >= 10000) {
      return value.toStringAsFixed(0);
    } else if (value >= 1000) {
      return value.toStringAsFixed(1);
    } else if (value >= 100) {
      return value.toStringAsFixed(1);
    } else {
      return value.toStringAsFixed(1);
    }
  }
}

class _GaugePainter extends CustomPainter {
  final double percentage;
  final Color color;
  final double value;

  _GaugePainter({
    required this.percentage,
    required this.color,
    required this.value,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height + 10);
    final radius = size.width / 2 * 0.85;

    // 背景轨道 - 渐变
    final bgGradient = SweepGradient(
      startAngle: pi,
      endAngle: 2 * pi,
      colors: [
        AppColors.surfaceLight.withValues(alpha: 0.3),
        AppColors.surfaceLight.withValues(alpha: 0.1),
      ],
    );

    final bgPaint = Paint()
      ..shader = bgGradient.createShader(
        Rect.fromCircle(center: center, radius: radius),
      )
      ..strokeWidth = 24
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      pi * 1.05,
      pi * 0.9,
      false,
      bgPaint,
    );

    // 进度条 - 发光效果
    final progressPaint = Paint()
      ..color = color
      ..strokeWidth = 24
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 8);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      pi * 1.05,
      pi * 0.9 * percentage,
      false,
      progressPaint,
    );

    // 进度条 - 主体
    final progressMainPaint = Paint()
      ..color = color
      ..strokeWidth = 24
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      pi * 1.05,
      pi * 0.9 * percentage,
      false,
      progressMainPaint,
    );

    // 刻度线
    final tickPaint = Paint()
      ..color = AppColors.textMuted.withValues(alpha: 0.3)
      ..strokeWidth = 2;

    for (int i = 0; i <= 10; i++) {
      final angle = pi * 1.05 + (pi * 0.9 * i / 10);
      final tickStart = Offset(
        center.dx + (radius - 18) * cos(angle),
        center.dy + (radius - 18) * sin(angle),
      );
      final tickEnd = Offset(
        center.dx + (radius + 8) * cos(angle),
        center.dy + (radius + 8) * sin(angle),
      );
      canvas.drawLine(tickStart, tickEnd, tickPaint);
    }

    // 指针
    final needleAngle = pi * 1.05 + (pi * 0.9 * percentage);
    final needleLength = radius * 0.75;
    final needleEnd = Offset(
      center.dx + needleLength * cos(needleAngle),
      center.dy + needleLength * sin(needleAngle),
    );

    // 指针发光
    final needleGlowPaint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    canvas.drawLine(center, needleEnd, needleGlowPaint);

    // 指针主体
    final needlePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(center, needleEnd, needlePaint);

    // 中心圆点 - 发光
    final centerGlowPaint = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

    canvas.drawCircle(center, 14, centerGlowPaint);

    // 中心圆点 - 主体
    final centerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, 10, centerPaint);

    // 中心圆点 - 内部
    final centerInnerPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, 6, centerInnerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
