import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';


// 卡通风格眨眼+随机移动小眼睛组件
class CartoonBlinkingEyes extends StatefulWidget {
  const CartoonBlinkingEyes({super.key});

  @override
  State<CartoonBlinkingEyes> createState() => _CartoonBlinkingEyesState();
}

class _CartoonBlinkingEyesState extends State<CartoonBlinkingEyes>
    with SingleTickerProviderStateMixin {
  late AnimationController _blinkController;
  late Animation<double> _blinkAnimation;
  Timer? _blinkTimer;
  Timer? _gazeTimer; // 控制眼珠移动的定时器
  final Random _random = Random();

  // 眼珠偏移量（控制上下左右看）
  Offset _leftEyeGaze = Offset.zero;
  Offset _rightEyeGaze = Offset.zero;

  // 眼珠移动范围限制（避免跑出眼眶）
  static const double _maxGazeX = 10.0; // 左右最大偏移
  static const double _maxGazeY = 8.0;  // 上下最大偏移

  @override
  void initState() {
    super.initState();
    // 卡通眨眼动画：更快更Q弹（200ms）
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

    // 卡通Q弹动画曲线
    _blinkAnimation = CurvedAnimation(
      parent: _blinkController,
      curve: Curves.easeInOutBack, // 带回弹的卡通曲线
      reverseCurve: Curves.easeInOutBack,
    );

    // 启动随机眨眼
    _startRandomBlink();
    // 启动随机眼珠移动
    _startRandomGaze();
  }

  // 随机间隔眨眼
  void _startRandomBlink() {
    _blinkTimer?.cancel();
    int delay = 1800 + _random.nextInt(2000);
    _blinkTimer = Timer(Duration(milliseconds: delay), () {
      if (mounted) {
        _blinkController.forward().then((_) => _blinkController.reverse());
        _startRandomBlink();
      }
    });
  }

  // 随机眼珠移动
  void _startRandomGaze() {
    _gazeTimer?.cancel();
    int delay = 2000 + _random.nextInt(2000);
    _gazeTimer = Timer(Duration(milliseconds: delay), () {
      if (mounted) {
        setState(() {
          // 随机生成左眼偏移量
          _leftEyeGaze = Offset(
            _random.nextDouble() * (_maxGazeX * 2) - _maxGazeX,
            _random.nextDouble() * (_maxGazeY * 2) - _maxGazeY,
          );
          // 随机生成右眼偏移量（和左眼略有不同，更自然）
          _rightEyeGaze = Offset(
            _random.nextDouble() * (_maxGazeX * 2) - _maxGazeX,
            _random.nextDouble() * (_maxGazeY * 2) - _maxGazeY,
          );
        });
        _startRandomGaze();
      }
    });
  }

  @override
  void dispose() {
    _blinkController.dispose();
    _blinkTimer?.cancel();
    _gazeTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _blinkAnimation,
      builder: (context, child) {
        // 卡通眨眼逻辑：闭眼时变成细线（高度趋近于0）
        double eyeHeight = 1 - _blinkAnimation.value;
        eyeHeight = eyeHeight < 0.05 ? 0.05 : eyeHeight;

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 卡通左眼（带随机偏移）
            _buildCartoonEye(eyeHeight, _leftEyeGaze),
            const SizedBox(width: 30), // 卡通小间距
            // 卡通右眼（带随机偏移）
            _buildCartoonEye(eyeHeight, _rightEyeGaze),
          ],
        );
      },
    );
  }

  // 构建单个卡通小眼睛（支持眼珠随机偏移）
  Widget _buildCartoonEye(double eyeHeight, Offset gazeOffset) {
    return Transform.scale(
      scaleY: eyeHeight, // 垂直缩放实现卡通眨眼
      child: Container(
        width: 60, // 小巧的卡通眼睛宽度
        height: 50, // 椭圆卡通眼睛高度
        decoration: BoxDecoration(
          color: Colors.white, // 纯白卡通眼白
          // 卡通粗黑边框（标志性特征）
          border: Border.all(
            color: Colors.black,
            width: 3, // 粗边框更卡通
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
          // 椭圆圆角（卡通眼睛经典形状）
          borderRadius: BorderRadius.circular(30),
          // 轻微卡通阴影
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 5,
              offset: Offset(2, 2),
            ),
          ],
        ),
        // 卡通小眼珠（根据偏移量定位）
        child: Align(
          // 结合偏移量定位眼珠（限制在中心区域）
          alignment: Alignment(
            gazeOffset.dx / _maxGazeX * 0.3, // 缩放偏移比例，避免眼珠贴边
            gazeOffset.dy / _maxGazeY * 0.3,
          ),
          child: Container(
            width: 15, // 极小的卡通眼珠
            height: 15,
            decoration: const BoxDecoration(
              color: Colors.black, // 纯黑卡通眼珠
              shape: BoxShape.circle,
              // 眼珠高光（卡通点睛）
              boxShadow: [
                BoxShadow(
                  color: Colors.white,
                  blurRadius: 2,
                  spreadRadius: 1,
                  offset: Offset(-2, -2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}