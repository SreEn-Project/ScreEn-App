import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/theme/app_tokens.dart';
import '../../app/theme/app_type.dart';
import 'app_field_group.dart';
import 'app_icon_button.dart';

/// 검색 입력창: 흰 둥근 창 + 1dp 테두리(포커스 시 primary).
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.hint,
    required this.onChanged,
  });

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          borderSide: BorderSide(color: color, width: width),
        );

    return DecoratedBox(
      decoration: const BoxDecoration(),
      child: TextField(
        onChanged: onChanged,
        style: theme.textTheme.bodyLarge,
        cursorColor: colors.primary,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: theme.textTheme.bodyLarge?.copyWith(
            color: colors.onSurfaceVariant,
          ),
          prefixIcon: Icon(
            Symbols.search_rounded,
            color: colors.onSurfaceVariant,
          ),
          filled: true,
          fillColor: colors.surfaceContainer,
          border: border(Colors.transparent),
          enabledBorder: border(Colors.transparent),
          focusedBorder: border(colors.primary, 1.5),
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }
}

/// 가는 알약 진행 막대. [value]가 null이면 얼마나 걸릴지 모르는 진행 중 표시(좌우로 오가는 막대)다.
class AppProgressBar extends StatefulWidget {
  const AppProgressBar({super.key, this.value, this.height = 6});

  final double? value;
  final double height;

  @override
  State<AppProgressBar> createState() => _AppProgressBarState();
}

class _AppProgressBarState extends State<AppProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void initState() {
    super.initState();
    if (widget.value == null) _controller.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(AppProgressBar old) {
    super.didUpdateWidget(old);
    if (widget.value == null && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (widget.value != null && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    const indeterminateWidth = 0.3;

    Widget fill(double factor, double align) => Align(
      alignment: Alignment(align, 0),
      child: FractionallySizedBox(
        widthFactor: factor,
        child: Container(
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            color: context.tokens.accentFill,
          ),
        ),
      ),
    );

    return Container(
      height: widget.height,
      clipBehavior: Clip.antiAlias,
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        color: colors.surfaceContainerHighest,
      ),
      child: widget.value == null
          ? AnimatedBuilder(
              animation: _controller,
              builder: (_, _) => fill(
                indeterminateWidth,
                -1 + 2 * Curves.easeInOut.transform(_controller.value),
              ),
            )
          : fill(widget.value!.clamp(0.0, 1.0), -1),
    );
  }
}

/// 값 조절 막대 (Material Slider 대신). 트랙은 가늘게, 손잡이는 흰 원 + primary 테두리.
class AppSlider extends StatelessWidget {
  const AppSlider({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.divisions,
  });

  final double value;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double> onChanged;

  double _snap(double v) {
    final clamped = v.clamp(min, max);
    if (divisions == null) return clamped;
    final step = (max - min) / divisions!;
    return min + ((clamped - min) / step).round() * step;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    const knob = 22.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth - knob;
        final t = (value - min) / (max - min);

        void update(Offset local) => onChanged(
          _snap(min + ((local.dx - knob / 2) / width) * (max - min)),
        );

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => update(d.localPosition),
          onHorizontalDragUpdate: (d) => update(d.localPosition),
          child: SizedBox(
            height: 36,
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: knob / 2),
                  child: AppProgressBar(value: t, height: 6),
                ),
                Positioned(
                  left: t * width,
                  child: Container(
                    width: knob,
                    height: knob,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.surface,
                      border: Border.all(color: colors.primary, width: 3),
                      boxShadow: context.tokens.cardShadow,
                    ),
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

/// 입력창 (시안 `.fld2`): 흰 면 + 회녹색 선 + 옅은 그림자, 모서리 14 · 높이 48 이상 · 글자 15. [obscure]면 입력을 가린다 (API 키 등).
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.obscure = false,
    this.onChanged,
    this.keyboardType,
    this.inputFormatters,
    this.maxLength,
    this.autofocus = false,
    this.textAlign = TextAlign.start,
    this.maxLines = 1,
    this.onSubmitted,
    this.enabled = true,
    this.focusNode,
    this.textInputAction,
    this.minLines = 1,
    this.suffix,
    this.highlighted = false,
    this.textStyle,
  });

  final TextEditingController controller;
  final String hint;
  final bool obscure;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final bool autofocus;
  final TextAlign textAlign;

  /// 여러 줄 입력이면 1보다 크게 (예문 등).
  final int maxLines;

  /// 처음부터 보이는 줄 수 (예문 칸 84).
  final int minLines;

  /// 칸 오른쪽 끝에 두는 버튼 (× 등).
  final Widget? suffix;

  /// 시트 안의 키 입력칸 (시안 `.fld`): 회녹색 면 + 초록 테두리.
  final bool highlighted;

  /// 입력 글자를 다르게 (테스트 답칸의 크고 굵은 글자).
  final TextStyle? textStyle;

  /// 키보드의 완료 키를 눌렀다.
  final ValueChanged<String>? onSubmitted;

  /// false면 입력할 수 없다 (정답을 보여 주는 동안 등).
  final bool enabled;

  /// 제출 뒤에도 키보드를 유지하려는 화면이 직접 포커스를 다룰 때.
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          borderSide: BorderSide(color: color, width: width),
        );

    final line = highlighted ? colors.tertiary : Colors.transparent;
    final style = theme.textTheme.bodyLarge?.copyWith(fontSize: AppType.title);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTokens.radiusButton),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        textInputAction: textInputAction,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        enabled: enabled,
        obscureText: obscure,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        maxLength: maxLength,
        autofocus: autofocus,
        textAlign: textAlign,
        minLines: minLines,
        maxLines: maxLines < minLines ? minLines : maxLines,
        autocorrect: false,
        // 추천을 끄면 Flutter가 Android 입력 유형을 "보이는 비밀번호"로 바꿔, 키보드가 영문으로 열리고
        // 다른 언어 입력이 막히기도 한다. 단어장 언어는 정해져 있지 않아 가리는 칸에서만 끈다.
        enableSuggestions: !obscure,
        style: textStyle ?? style,
        cursorColor: colors.primary,
        decoration: InputDecoration(
          hintText: hint,
          counterText: '',
          hintStyle: style?.copyWith(color: colors.onSurfaceVariant),
          isDense: true,
          suffixIcon: suffix,
          filled: true,
          fillColor: FieldGroupScope.of(context)
              ? colors.surface
              : colors.surfaceContainer,
          border: border(line),
          enabledBorder: border(line),
          disabledBorder: border(line),
          focusedBorder: border(colors.primary, 1.5),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppTokens.rowPaddingH,
            vertical: 16,
          ),
        ),
      ),
    );
  }
}

/// 상단 바 안의 검색 칸 (시안 `.bar2 .qf`): 높이 44 · 회녹색 면 + 초록 테두리, 글이 있으면 × 지우기.
class AppBarSearchField extends StatelessWidget {
  const AppBarSearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.clearLabel,
    required this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hint;
  final String clearLabel;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final style = theme.textTheme.bodyMedium?.copyWith(fontSize: AppType.bodyL);
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        border: Border.all(color: colors.primary, width: 1.5),
        borderRadius: BorderRadius.circular(AppTokens.radiusS),
      ),
      padding: const EdgeInsets.only(left: 14),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              autofocus: true,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              textInputAction: TextInputAction.search,
              cursorColor: colors.primary,
              style: style,
              decoration: InputDecoration(
                isCollapsed: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: hint,
                hintStyle: style?.copyWith(color: colors.onSurfaceVariant),
              ),
            ),
          ),
          ValueListenableBuilder(
            valueListenable: controller,
            builder: (context, value, _) => value.text.isEmpty
                ? const SizedBox(width: 14)
                : AppIconButton(
                    icon: Symbols.close_rounded,
                    tooltip: clearLabel,
                    plain: true,
                    size: 40,
                    iconSize: 18,
                    onPressed: () {
                      controller.clear();
                      onChanged('');
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
