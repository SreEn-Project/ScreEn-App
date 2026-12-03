import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../view_models/app_info_view_model.dart';

final _gemmaTermsUrl = Uri.parse('https://ai.google.dev/gemma/terms');

/// 앱 정보 (S-08, FL-14, 시안 "앱 정보").
/// 버전은 package_info_plus, 라이선스는 showLicensePage. 이용 약관 · 개인정보 처리방침은 주소가 정해지면 연다.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final version = ref.watch(appInfoProvider).value?.displayVersion;
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    void notYet() => AppToast.show(context, l10n.notReady);

    return AppPage(
      title: l10n.aboutTitle,
      padding: EdgeInsets.zero,
      topPadding: 0,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppTokens.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      l10n.appTitle,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontSize: AppType.tile,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (version != null) ...[
                    const SizedBox(width: AppTokens.space8),
                    AppBadge(label: version),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              Text(l10n.aboutTagline, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        AppRowSection(
          title: l10n.aboutSectionLegal,
          children: [
            AppSettingRow(title: l10n.aboutTerms, onTap: notYet),
            AppSettingRow(title: l10n.aboutPrivacy, onTap: notYet),
            AppSettingRow(
              title: l10n.aboutLicenses,
              onTap: () => showLicensePage(
                context: context,
                applicationName: l10n.appTitle,
                applicationVersion: version,
              ),
            ),
            AppSettingRow(
              title: l10n.aboutGemmaTerms,
              onTap: () => launchUrl(
                _gemmaTermsUrl,
                mode: LaunchMode.externalApplication,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
