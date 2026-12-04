import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';

/// 뜻 하나에 딸린 예문 칸 (AD-03, AD-06). 예문은 선택이라 [controller]가 없으면 "예문 추가" 칩만 보이고,
/// 칸의 ×를 누르면 다시 칩으로 돌아간다. 단어 수정 화면과 단어 담기 화면이 같이 쓴다.
class ExampleField extends StatelessWidget {
  const ExampleField({
    super.key,
    required this.controller,
    required this.onAdd,
    required this.onRemove,
    this.onChanged,
  });

  final TextEditingController? controller;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = this.controller;
    if (controller == null) {
      return Align(
        alignment: Alignment.centerLeft,
        child: AppAddChip(label: l10n.vocabAddSentence, onTap: onAdd),
      );
    }
    return AppTextField(
      controller: controller,
      hint: l10n.vocabOptSentence,
      minLines: 2,
      maxLines: 6,
      onChanged: onChanged,
      suffix: AppIconButton(
        icon: LucideIcons.x,
        iconSize: 18,
        tooltip: l10n.vocabRemoveSentence,
        plain: true,
        size: 40,
        onPressed: onRemove,
      ),
    );
  }
}
