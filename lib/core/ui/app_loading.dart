import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';
import '../../app/theme/app_type.dart';

/// 로딩 규칙 (시안 "토스트 · 확인창 · 로딩"):
/// 1초 안에 끝나는 일은 로딩을 보이지 않는다. 2초 넘으면 [AppSpinner],
/// 용량이 있으면 [AppProgressBar], 목록은 [AppSkeleton]. 화면에서 Material 진행 표시를 직접 쓰지 않는다.

/// 원형 스피너: 연한 트랙 + 초록 호, 지름 28 · 두께 3.
class AppSpinner extends StatelessWidget {
  const AppSpinner({super.key, this.size = 28, this.strokeWidth = 3});

  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: size,
      child: CircularProgressIndicator(
        strokeWidth: strokeWidth,
        color: context.tokens.accentFill,
        backgroundColor: colors.surfaceContainerHighest,
        strokeCap: StrokeCap.round,
      ),
    );
  }
}

/// 스피너 + 한 줄 설명 칸 ("번역하는 중…"): 회녹색 면, 모서리 14.
class AppLoadingRow extends StatelessWidget {
  const AppLoadingRow(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppTokens.radiusButton),
      ),
      child: Row(
        children: [
          const AppSpinner(),
          const SizedBox(width: AppTokens.space12),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: AppType.body,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 목록 자리 표시 막대 (스켈레톤): 은은하게 밝아졌다 어두워진다.
class AppSkeleton extends StatefulWidget {
  const AppSkeleton({super.key, this.width, this.height = 12, this.radius = 8});

  final double? width;
  final double height;
  final double radius;

  @override
  State<AppSkeleton> createState() => _AppSkeletonState();
}

class _AppSkeletonState extends State<AppSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, _) => Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: Color.lerp(
            colors.surfaceContainerHigh,
            colors.surfaceContainerLow,
            _controller.value,
          ),
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    );
  }
}

/// 진행 링 (외운 비율 · 학습 결과 점수): 연한 트랙 + 초록 호 + 가운데 글자.
class AppProgressRing extends StatelessWidget {
  const AppProgressRing({
    super.key,
    required this.value,
    required this.label,
    this.size = 84,
    this.strokeWidth = 10,
    this.labelSize = AppType.title,
  });

  /// 0~1.
  final double value;
  final String label;
  final double size;
  final double strokeWidth;
  final double labelSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: value.clamp(0.0, 1.0),
            strokeWidth: strokeWidth,
            strokeCap: StrokeCap.butt,
            // 선을 안쪽으로 그려 링이 size를 넘지 않게 한다 (기본은 선 굵기의 절반이 밖으로 나간다).
            strokeAlign: CircularProgressIndicator.strokeAlignInside,
            color: context.tokens.accentFill,
            backgroundColor: colors.surfaceContainerHighest,
          ),
          Center(
            child: Text(
              label,
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: labelSize,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
