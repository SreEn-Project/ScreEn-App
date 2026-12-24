import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';
import 'app_centered.dart';
import 'app_header.dart';
import 'app_section.dart';

/// 화면 틀: 배경 + 가운데 제목 헤더 + 스크롤 본문 (Scaffold · AppBar 대신 화면에서 쓰는 것).
/// [header]가 없으면 [title]로 [AppHeader]를 만든다. 둘 다 없으면 헤더 없음.
/// [withBottomNav]이면 하단 탭바에 가리지 않도록 아래 여백을 더 둔다.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    this.title,
    this.header,
    this.headerTrailing,
    this.children = const [],
    this.placeholder,
    this.withBottomNav = false,
    this.bottom,
    this.topPadding,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppTokens.pagePadding,
    ),
  });

  final String? title;
  final Widget? header;
  final Widget? headerTrailing;
  final List<Widget> children;

  /// 보여 줄 것이 없을 때(`AppEmptyState`) [children] 대신 헤더 아래 남은 영역 정가운데에 둔다.
  final Widget? placeholder;
  final bool withBottomNav;

  /// 본문 맨 위 여백 (정하지 않으면 헤더가 있으면 8, 없으면 16).
  final double? topPadding;

  /// 스크롤 밖 하단 고정 영역 (예: 계속하기 버튼).
  final Widget? bottom;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final top =
        header ??
        (title != null
            ? AppHeader(title: title!, trailing: headerTrailing)
            : null);

    return Scaffold(
      body: SafeArea(
        bottom: !withBottomNav,
        child: AppHeaderColumn(
          children: [
            ?top,
            Expanded(
              child: placeholder != null
                  ? Padding(
                      padding: EdgeInsets.only(
                        bottom: withBottomNav ? AppTokens.bottomNavSpace : 0,
                      ),
                      child: AppCentered(child: placeholder!),
                    )
                  : ListView(
                      padding: padding.copyWith(
                        top: topPadding ?? (top == null ? 16 : 8),
                        bottom: withBottomNav
                            ? AppTokens.bottomNavSpace + 16
                            : 32,
                      ),
                      children: children,
                    ),
            ),
            if (bottom != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppTokens.pagePadding,
                  8,
                  AppTokens.pagePadding,
                  24,
                ),
                child: bottom,
              ),
          ],
        ),
      ),
    );
  }
}

/// 설정형 화면의 한 묶음 (시안 "설정"): 회색 구역 제목 + 옅은 면 행 묶음(모서리 20).
/// 부모(AppPage)는 좌우 여백 없이(`padding: EdgeInsets.zero`) 써야 한다 (묶음이 스스로 20을 뗀다).
/// 안쪽 [AppCard.flat] 행은 평평한 구역 여백(4)을 쓰므로 12를 더해 묶음 안쪽 16에 맞춘다.
class AppSection extends StatelessWidget {
  const AppSection({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionBand(title),
          AppTileGroup(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: child,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
