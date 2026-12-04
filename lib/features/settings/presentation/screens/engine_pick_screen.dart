import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/l10n/labels.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/translator_settings.dart';
import '../view_models/engine_order_view_model.dart';

/// 사용할 엔진 (시안 "사용할 엔진"): 위에서부터 차례로 시도한다. 손잡이를 끌어 ML Kit을 포함한 순서를 바꾸고,
/// AI는 스위치로 켜고 끈다. 아직 쓸 수 없는 AI는 흐리게 보이며 누르면 준비하는 화면으로 간다.
class EnginePickScreen extends ConsumerWidget {
  const EnginePickScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final plan =
        ref.watch(engineOrderViewModelProvider).value ?? defaultEnginePlan;
    final active = ref.watch(activeEngineProvider);
    final ready = ref.watch(readyAiEnginesProvider);
    final model = ref.read(engineOrderViewModelProvider.notifier);

    bool usable(EngineType engine) =>
        engine == EngineType.mlKit || ready.contains(engine);

    String status(EngineType engine) => engine == active
        ? l10n.engineInUse
        : engine == EngineType.mlKit
        ? l10n.engineMlKitShort
        : !ready.contains(engine)
        ? (engine == EngineType.gemma
              ? l10n.engineNotDownloaded
              : l10n.engineKeyNeeded)
        : plan.disabled.contains(engine)
        ? l10n.engineOff
        : l10n.engineReady;

    Widget trailing(int index, EngineType engine) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (engine == EngineType.mlKit)
          Text(
            l10n.engineAlways,
            style: theme.textTheme.labelLarge?.copyWith(
              fontSize: AppType.body,
              fontWeight: FontWeight.w700,
              color: colors.primary,
            ),
          )
        else if (usable(engine))
          AppSwitch(
            value: !plan.disabled.contains(engine),
            onChanged: (value) => model.setEnabled(engine, value),
          ),
        const SizedBox(width: AppTokens.space8),
        ReorderableDragStartListener(
          index: index,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(
              LucideIcons.gripVertical,
              size: 18,
              color: context.tokens.mute,
            ),
          ),
        ),
      ],
    );

    return Scaffold(
      body: SafeArea(
        child: AppHeaderColumn(
          children: [
            AppHeader(title: l10n.enginePickTitle),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 32),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(40, 16, 40, 4),
                    child: Text(
                      l10n.enginePickHint,
                      style: theme.textTheme.bodySmall?.copyWith(height: 1.6),
                    ),
                  ),
                  AppSectionBand(l10n.enginePriority),
                  AppTileGroup(
                    children: [
                      ReorderableListView(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        buildDefaultDragHandles: false,
                        onReorderItem: model.move,
                        children: [
                          for (final (i, engine) in plan.order.indexed)
                            DecoratedBox(
                              key: ValueKey(engine),
                              decoration: BoxDecoration(
                                color: colors.surface,
                                border: i == 0
                                    ? null
                                    : Border(
                                        top: BorderSide(
                                          color: colors.outlineVariant,
                                        ),
                                      ),
                              ),
                              child: _EngineRow(
                                number: i + 1,
                                title: l10n.engineShortName(engine),
                                subtitle: status(engine),
                                dimmed: !usable(engine),
                                trailing: trailing(i, engine),
                                onTap: () {
                                  // 쓸 수 있으면 1순위로 올리고(꺼져 있으면 켠다), 아니면 준비하는 화면으로.
                                  if (usable(engine)) {
                                    model.useFirst(engine);
                                  } else {
                                    context.push(
                                      engine == EngineType.gemma
                                          ? AppRoutes.gemma
                                          : AppRoutes.aiSetup,
                                    );
                                  }
                                },
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EngineRow extends StatelessWidget {
  const _EngineRow({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.onTap,
    this.dimmed = false,
  });

  final int number;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback onTap;

  /// 아직 쓸 수 없는 엔진: 번호와 글을 흐리게 한다 (끌기 손잡이는 그대로).
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Pressable(
      onTap: onTap,
      scale: 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.pagePadding,
          vertical: AppTokens.space12,
        ),
        child: Row(
          children: [
            Expanded(
              child: Opacity(
                opacity: dimmed ? 0.45 : 1,
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.primaryContainer,
                      ),
                      child: Text(
                        '$number',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontSize: AppType.caption,
                          fontWeight: FontWeight.w800,
                          color: colors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: rowTitleStyle(theme)),
                          const SizedBox(height: 3),
                          Text(
                            subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: AppType.caption,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}
