import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

// 引入时间弧组件
import 'time_arc.dart';
// 引入你原本的文件
import 'timeDisplay.dart';
import 'eyes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await WakelockPlus.enable();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '竖长条时间+卡通小眼睛',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const LongBarTimeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class LongBarTimeScreen extends StatelessWidget {
  const LongBarTimeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: OrientationBuilder(
        builder: (context, orientation) {
          // 核心修改：使用 Stack 实现悬浮效果
          Widget timeWithArc = const Stack(
            fit: StackFit.expand,
            children: [
              // 1. 底层：原本的时间显示组件 (铺满)
              LongBarTimeDisplay(),

              // 2. 上层：透明悬浮的时间弧
              Positioned(
                top: 40, // 尺寸变大后，适当调大top值避免贴边
                left: 0,
                right: 0,
                child: Center(
                  // 确保时间弧背景透明，直接悬浮
                  child: Opacity(
                    // 可以稍微加一点透明度，让它看起来像“悬浮”的UI
                    opacity: 0.95,
                    child: TimeArcWidget(
                      size: Size(280, 200), // ✅ 核心修改：调大尺寸（原180,120）
                      // 建议：可以把指针颜色改得更亮一点，增强悬浮感
                      pointerColor: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          );

          // 横屏
          if (orientation == Orientation.landscape) {
            return Row(
              children: [
                Expanded(flex: 1, child: timeWithArc),
                Expanded(
                  flex: 2,
                  child: Container(
                    color: const Color(0xFFF8FAFC),
                    child: const Center(child: CartoonBlinkingEyes()),
                  ),
                ),
              ],
            );
          }

          // 竖屏
          return Column(
            children: [
              Expanded(flex: 1, child: timeWithArc),
              Expanded(
                flex: 2,
                child: Container(
                  color: const Color(0xFFF8FAFC),
                  child: const Center(child: CartoonBlinkingEyes()),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}