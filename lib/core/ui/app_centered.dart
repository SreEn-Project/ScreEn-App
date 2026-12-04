import 'package:flutter/material.dart';

/// 남은 영역의 정가운데(가로 · 세로)에 [child]를 둔다. 빈 상태처럼 화면에 그것만 있을 때 쓴다.
/// 키보드가 올라와 자리가 모자라면 스크롤된다. 높이가 정해진 곳(`Expanded` 등)에서 쓴다.
class AppCentered extends StatelessWidget {
  const AppCentered({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: constraints.maxWidth,
          minHeight: constraints.maxHeight,
        ),
        child: Center(child: child),
      ),
    ),
  );
}
