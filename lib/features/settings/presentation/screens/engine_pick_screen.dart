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
import '../view_models/engine_view_model.dart';

/// 사용할 엔진 (시안 "사용할 엔진"): 위에서부터 차례로 시도하고 마지막은 항상 ML Kit.
/// 손잡이를 끌어 순서를 바꾼다. 아직 쓸 수 없는 엔진을 누르면 준비하는 화면으로 간다.
class EnginePickScreen extends ConsumerWidget {
  const EnginePickScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final order =
        ref.watch(engineOrderViewModelProvider).value ?? defaultAiOrder;
    final current =
        ref.watch(engineViewModelProvider).value ?? EngineType.mlKit;
    final ready = ref.watch(readyAiEnginesProvider);
    final model = ref.read(engineOrderViewModelProvider.notifier);

    String status(EngineType engine) => engine == current
        ? l10n.engineInUse
        : ready.contains(engine)
        ? l10n.engineReady
        : engine == EngineType.gemma
        ? l10n.engineNotDownloaded
        : l10n.engineKeyNeeded;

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
                          for (final (i, engine) in order.indexed)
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
                                trailing: ReorderableDragStartListener(
                                  index: i,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: Icon(
                                      LucideIcons.gripVertical,
                                      size: 18,
                                      color: context.tokens.mute,
                                    ),
                                  ),
                                ),
                                onTap: () {
                                  if (ready.contains(engine)) {
                                    model.move(i, 0);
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
                  AppSectionBand(l10n.engineLastResort),
                  AppTileGroup(
                    children: [
                      _EngineRow(
                        number: order.length + 1,
                        title: l10n.engineShortName(EngineType.mlKit),
                        subtitle: l10n.engineMlKitShort,
                        trailing: Text(
                          l10n.engineAlways,
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontSize: AppType.body,
                            fontWeight: FontWeight.w700,
                            color: colors.primary,
                          ),
                        ),
                        onTap: () => ref
                            .read(engineViewModelProvider.notifier)
                            .select(EngineType.mlKit),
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
  });

  final int number;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback onTap;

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
            trailing,
          ],
        ),
      ),
    );
  }
}
