import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:async';

/// 24小时时间弧 - 可复用组件
class TimeArcWidget extends StatefulWidget {
  /// 组件尺寸（默认300x200）
  final Size size;

  /// 自定义样式：弧的颜色渐变
  final List<Color>? arcGradientColors;

  /// 自定义样式：指针颜色
  final Color? pointerColor;

  const TimeArcWidget({
    super.key,
    this.size = const Size(300, 200),
    this.arcGradientColors,
    this.pointerColor,
  });

  @override
  State<TimeArcWidget> createState() => _TimeArcWidgetState();
}

class _TimeArcWidgetState extends State<TimeArcWidget> {
  late DateTime _currentTime;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _currentTime = DateTime.now();
    // 1秒更新一次（性能无压力）
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _currentTime = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel(); // 销毁时取消定时器，避免内存泄漏
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: widget.size,
      painter: TimeArcPainter(
        currentTime: _currentTime,
        arcGradientColors: widget.arcGradientColors,
        pointerColor: widget.pointerColor,
      ),
    );
  }
}

/// 时间弧绘制器（内部使用，外部无需关注）
class TimeArcPainter extends CustomPainter {
  final DateTime currentTime;
  final List<Color>? arcGradientColors;
  final Color? pointerColor;

  const TimeArcPainter({
    required this.currentTime,
    this.arcGradientColors,
    this.pointerColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. 基础配置：改为相对尺寸计算
    final center = Offset(size.width / 2, size.height / 2);

    // 以控件短边为基准，计算自适应尺寸
    final shortestSide = size.shortestSide;

    // 弧的粗细：占短边的 10%
    final strokeWidth = shortestSide * 0.10;

    // 弧的半径：尽量撑满，减去粗细和一点点边距
    final arcRadius = (shortestSide - strokeWidth) / 2 * 0.95;

    // 指针轨道半径：刚好在弧的外侧中心线上
    final pointerRadius = arcRadius + strokeWidth / 2;

    // 指针头部大小：根据弧的粗细自适应
    final pointerHeadRadius = strokeWidth * 0.4;

    // 2. 绘制渐变24小时弧
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final arcRect = Rect.fromCircle(center: center, radius: arcRadius);
    // 使用自定义渐变颜色，无则用默认
    final gradient = LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: arcGradientColors ?? const [
        Colors.greenAccent,
        Colors.blue,
        Colors.deepPurpleAccent,
        Colors.purple,
      ],
    );
    arcPaint.shader = gradient.createShader(arcRect);

    const startAngle = -math.pi * 0.15;
    const totalSweepAngle = -math.pi * 0.7;
    canvas.drawArc(
      arcRect,
      startAngle,
      totalSweepAngle,
      false,
      arcPaint,
    );

    // 3. 时间映射计算（指针位置）
    final totalHours = currentTime.hour + currentTime.minute / 60 + currentTime.second / 3600;
    final progressRatio = totalHours / 24;
    final pointerAngle = startAngle + (1 - progressRatio) * totalSweepAngle;

    // 指针头部坐标
    final pointerHeadPos = Offset(
      center.dx + pointerRadius * math.cos(pointerAngle),
      center.dy + pointerRadius * math.sin(pointerAngle),
    );

    // 4. 绘制指针头部（默认颜色设为橙色 orange）
    final pointerColor = this.pointerColor ?? Colors.orange; // ✅ 这里改为 orange
    final shadowPaint = Paint()
      ..color = pointerColor.withValues(alpha: 0.6)
      ..style = PaintingStyle.fill
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, pointerHeadRadius);
    final shadowOffset = Offset(0, pointerHeadRadius / 2);
    canvas.drawCircle(pointerHeadPos + shadowOffset, pointerHeadRadius, shadowPaint);

    final headPaint = Paint()
      ..color = pointerColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(pointerHeadPos, pointerHeadRadius, headPaint);

    // ✅ 已删除：第5步“圆心装饰”的代码
  }

  @override
  bool shouldRepaint(covariant TimeArcPainter oldDelegate) {
    return oldDelegate.currentTime != currentTime ||
        oldDelegate.arcGradientColors != arcGradientColors ||
        oldDelegate.pointerColor != pointerColor;
  }
}