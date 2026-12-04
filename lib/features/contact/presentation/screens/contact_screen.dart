import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/inquiry.dart';
import '../view_models/contact_view_model.dart';

/// 문의하기 (시안 "문의하기"): 종류 · 내용 · 함께 보낼 것(기기 정보, 스크린샷)을 채워 메일 앱으로 넘긴다.
/// 서버 없이 보내며, 사용자가 메일 앱에서 보내기를 눌러야 전달된다.
class ContactScreen extends ConsumerStatefulWidget {
  const ContactScreen({super.key});

  @override
  ConsumerState<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends ConsumerState<ContactScreen> {
  final _message = TextEditingController();

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final form = ref.watch(contactViewModelProvider);
    final model = ref.read(contactViewModelProvider.notifier);
    final small = theme.textTheme.bodySmall?.copyWith(
      fontSize: AppType.caption,
    );

    String typeName(InquiryType type) => switch (type) {
      InquiryType.bug => l10n.contactTypeBug,
      InquiryType.quality => l10n.contactTypeQuality,
      InquiryType.idea => l10n.contactTypeIdea,
      InquiryType.other => l10n.contactTypeOther,
    };

    Future<void> send() async {
      final opened = await model.send('[ScreEn] ${typeName(form.type)}');
      if (!opened && context.mounted) {
        // 메일 앱이 없으면 다른 곳에서 보낼 수 있게 받는 주소를 건넨다.
        AppToast.show(
          context,
          l10n.contactNoMailApp,
          kind: AppMessageKind.error,
          actionLabel: l10n.contactCopyAddress,
          onAction: () async {
            await Clipboard.setData(const ClipboardData(text: contactEmail));
            if (context.mounted) {
              AppToast.show(context, l10n.contactAddressCopied);
            }
          },
        );
      }
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: AppHeaderColumn(
          children: [
            AppHeader(title: l10n.contactTitle),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: AppTokens.space16),
                children: [
                  AppFormLabel(l10n.contactType),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.formInset,
                    ),
                    child: AppChoiceBar<InquiryType>(
                      values: InquiryType.values,
                      selected: form.type,
                      label: typeName,
                      onChanged: model.setType,
                    ),
                  ),
                  AppFormLabel(l10n.contactMessage),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.formInset,
                    ),
                    child: AppTextField(
                      controller: _message,
                      hint: l10n.contactHint,
                      minLines: 6,
                      maxLines: 12,
                      maxLength: maxInquiryLength,
                      keyboardType: TextInputType.multiline,
                      onChanged: model.setMessage,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppTokens.formInset,
                      6,
                      AppTokens.formInset,
                      AppTokens.space12,
                    ),
                    child: Text(
                      l10n.contactCount(
                        form.message.characters.length,
                        maxInquiryLength,
                      ),
                      textAlign: TextAlign.end,
                      style: small,
                    ),
                  ),
                  AppRowSection(
                    title: l10n.contactAttachBand,
                    children: [
                      AppSettingRow(
                        title: l10n.contactDeviceInfo,
                        subtitle: l10n.contactDeviceInfoSub,
                        trailing: AppSwitch(
                          value: form.includeDeviceInfo,
                          onChanged: model.setIncludeDeviceInfo,
                        ),
                      ),
                      AppSettingRow(
                        title: l10n.contactShots,
                        subtitle: l10n.contactShotsSub(maxInquiryScreenshots),
                        value: form.screenshots.isEmpty
                            ? l10n.contactShotsAdd
                            : l10n.contactShotsCount(
                                form.screenshots.length,
                                maxInquiryScreenshots,
                              ),
                        // 다 붙였으면 더할 수 없다.
                        enabled:
                            form.screenshots.length < maxInquiryScreenshots,
                        onTap: model.pickScreenshots,
                      ),
                      // 붙인 사진을 바로 보여 준다: 타일의 × 로 빼고 + 로 더한다.
                      if (form.screenshots.isNotEmpty)
                        AppImageStrip(
                          images: [
                            for (final path in form.screenshots)
                              ResizeImage(FileImage(File(path)), width: 360),
                          ],
                          slots: maxInquiryScreenshots,
                          onRemove: model.removeScreenshot,
                          removeLabel: l10n.contactShotsRemove,
                          addLabel: l10n.contactShotsAdd,
                          onAdd: form.screenshots.length < maxInquiryScreenshots
                              ? model.pickScreenshots
                              : null,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            AppBottomBar(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.contactSendHint,
                    textAlign: TextAlign.center,
                    style: small,
                  ),
                  const SizedBox(height: 10),
                  AppButton(
                    label: l10n.contactSend,
                    height: 52,
                    onPressed: form.canSend ? send : null,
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
