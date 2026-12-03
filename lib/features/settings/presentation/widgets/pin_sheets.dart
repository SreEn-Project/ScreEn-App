import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../view_models/api_key_pin_view_model.dart';

const pinLength = 4;

/// 4자리 PIN 입력 시트 (NA-13). 네 자리가 차면 [validate]를 부르고, 오류 문구를 돌려주면 시트에 보여 주며
/// null이면 닫으면서 입력한 PIN을 돌려준다. 닫으면 null.
Future<String?> showPinSheet(
  BuildContext context, {
  required String title,
  String? body,
  Future<String?> Function(String pin)? validate,
}) {
  return showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _PinSheet(title: title, body: body, validate: validate),
  );
}

class _PinSheet extends StatefulWidget {
  const _PinSheet({required this.title, this.body, this.validate});

  final String title;
  final String? body;
  final Future<String?> Function(String pin)? validate;

  @override
  State<_PinSheet> createState() => _PinSheetState();
}

class _PinSheetState extends State<_PinSheet> {
  final _controller = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _changed(String value) async {
    if (_error != null) setState(() => _error = null);
    if (value.length != pinLength || _busy) return;
    setState(() => _busy = true);
    final error = await widget.validate?.call(value);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(value);
      return;
    }
    _controller.clear();
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTokens.pagePadding,
            0,
            AppTokens.pagePadding,
            AppTokens.sectionGap,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.title, style: theme.textTheme.titleLarge),
              if (widget.body != null) ...[
                const SizedBox(height: AppTokens.space8),
                Text(widget.body!, style: theme.textTheme.bodyMedium),
              ],
              const SizedBox(height: AppTokens.sectionGap),
              AppTextField(
                controller: _controller,
                hint: '••••',
                obscure: true,
                autofocus: true,
                maxLength: pinLength,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: _changed,
              ),
              if (_error != null) ...[
                const SizedBox(height: AppTokens.space8),
                AppNotice.error(_error!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// PIN을 잊었을 때: 키를 지우고 초기화할지 묻는다. 하겠다고 하면 true.
Future<bool> showPinResetSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showAppConfirm(
    context,
    title: l10n.pinResetTitle,
    message: l10n.pinResetBody,
    confirmLabel: l10n.pinResetConfirm,
    cancelLabel: l10n.pinCancel,
    destructive: true,
  );
}

ApiKeyPinViewModel _pinModel(WidgetRef ref) =>
    ref.read(apiKeyPinViewModelProvider.notifier);

/// PIN을 받아 잠금을 푼다. 닫으면 null.
Future<String?> showPinUnlockSheet(BuildContext context, WidgetRef ref) {
  final l10n = AppLocalizations.of(context);
  final model = _pinModel(ref);
  return showPinSheet(
    context,
    title: l10n.pinEnterTitle,
    body: l10n.pinEnterBody,
    validate: (pin) async => await model.unlock(pin) ? null : l10n.pinWrong,
  );
}

/// 새 PIN을 두 번 받아 돌려준다. 취소하면 null.
Future<String?> _askNewPin(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final first = await showPinSheet(
    context,
    title: l10n.pinNewTitle,
    body: l10n.pinNewBody,
  );
  if (first == null || !context.mounted) return null;
  return showPinSheet(
    context,
    title: l10n.pinConfirmTitle,
    validate: (pin) async => pin == first ? null : l10n.pinMismatch,
  );
}

Future<void> enablePin(BuildContext context, WidgetRef ref) async {
  final model = _pinModel(ref);
  final pin = await _askNewPin(context);
  if (pin != null) await model.enable(pin);
}

Future<void> disablePin(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final model = _pinModel(ref);
  await showPinSheet(
    context,
    title: l10n.pinCurrentTitle,
    body: l10n.pinEnterBody,
    validate: (pin) async => await model.disable(pin) ? null : l10n.pinWrong,
  );
}

Future<void> changePin(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final model = _pinModel(ref);
  final current = await showPinSheet(
    context,
    title: l10n.pinCurrentTitle,
    body: l10n.pinEnterBody,
    validate: (pin) async => await model.verify(pin) ? null : l10n.pinWrong,
  );
  if (current == null || !context.mounted) return;
  final next = await _askNewPin(context);
  if (next != null) await model.change(current, next);
}

/// PIN 분실: 확인을 받고 키와 PIN을 지운다.
Future<void> forgotPin(BuildContext context, WidgetRef ref) async {
  final model = _pinModel(ref);
  if (await showPinResetSheet(context)) await model.reset();
}
