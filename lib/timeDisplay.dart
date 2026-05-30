import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:async';

class LongBarTimeDisplay extends StatefulWidget {
  const LongBarTimeDisplay({super.key});

  @override
  State<LongBarTimeDisplay> createState() => _LongBarTimeDisplayState();
}

class _LongBarTimeDisplayState extends State<LongBarTimeDisplay> {
  String _hourMinute = '';
  String _second = '';
  String _currentDate = '';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) _updateTime();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _updateTime() {
    final now = DateTime.now();
    _hourMinute = DateFormat('HH:mm').format(now);
    _second = DateFormat('ss').format(now);
    _currentDate = DateFormat('yyyy-MM-dd').format(now);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // 1. 获取屏幕方向和尺寸
    final Orientation orientation = MediaQuery.of(context).orientation;
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    // 2. 适配横竖屏的容器宽度
    double containerWidth;
    if (orientation == Orientation.portrait) {
      containerWidth = screenWidth; // 竖屏占满宽度
    } else {
      containerWidth = screenWidth / 3; // 横屏保持原有逻辑
    }

    // 3. 适配横竖屏的核心参数（重点压缩竖屏间距和字体缩放）
    double baseFont;
    double horizontalPadding;
    double verticalPadding;
    double scaleY;
    double hourMinuteSpacing;
    double secondSpacing;
    double dateSpacing;

    if (orientation == Orientation.portrait) {
      // 竖屏：进一步压缩间距+降低字体比例，避免溢出
      baseFont = containerWidth * 0.2; // 从0.25降到0.2，减少文字高度
      horizontalPadding = containerWidth * 0.05;
      verticalPadding = containerWidth * 0.05; // 从0.1降到0.05，减少内边距
      scaleY = 2.0; // 从2.5降到2.0，减少文字垂直缩放高度
      hourMinuteSpacing = containerWidth * 0.08;
      secondSpacing = containerWidth * 0.05; // 从0.1降到0.05，压缩时分-秒间距
      dateSpacing = containerWidth * 0.03; // 从0.05降到0.03，压缩秒-日期间距
    } else {
      // 横屏：保持原有逻辑
      baseFont = containerWidth * 0.18;
      horizontalPadding = containerWidth * 0.05;
      verticalPadding = containerWidth * 0.2;
      scaleY = containerWidth > 200 ? 2.8 : 2.0;
      hourMinuteSpacing = containerWidth * 0.08;
      secondSpacing = containerWidth * 0.18;
      dateSpacing = containerWidth * 0.1;
    }

    return Container(
      width: containerWidth,
      height: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFF0A1929),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      clipBehavior: Clip.hardEdge,
      // 核心修复：用SingleChildScrollView兜底 + Center包裹，彻底防止溢出
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(), // 禁止滚动，仅兜底
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min, // 关键：Column仅占内容所需高度，而非全屏
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Transform.scale(
                scaleX: 1.2,
                scaleY: scaleY,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _hourMinute,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: baseFont,
                      color: const Color(0xFF64FFDA),
                      letterSpacing: hourMinuteSpacing,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                    softWrap: false,
                  ),
                ),
              ),
              SizedBox(height: secondSpacing),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  _second,
                  style: TextStyle(
                    fontSize: baseFont * 0.5,
                    color: const Color(0xFF81C784),
                    fontWeight: FontWeight.normal,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: dateSpacing),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  _currentDate,
                  style: TextStyle(
                    fontSize: baseFont * 0.25,
                    color: const Color(0xFF81C784),
                    letterSpacing: containerWidth * 0.02,
                    fontWeight: FontWeight.w400,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}