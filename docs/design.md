# 디자인 가이드

방향: **흰 바탕 · 떠 있는 카드 · 초록 주색 + 수채화 파스텔 6색, 모서리 중간(14~16)** (2026-11 새 시안, D-073). 이전 방향(흰 톤 + 연한 초록, D-008)을 대체한다.
시안: claude.ai Design 캔버스 "ScreEn 와이어프레임" (규칙 보드: 색 · UI 모양 규칙 / 다크 모드 색 토큰 / 토스트 · 확인창 · 로딩 / 파스텔 색 지정).
Flutter 앱 화면과 네이티브 오버레이(Compose)가 같은 토큰을 쓴다.
코드 위치: `lib/app/theme/` (`app_colors.dart` 색, `app_pastel.dart` 파스텔 6색, `app_tokens.dart` 그림자 · 치수, `app_theme.dart` 컴포넌트 테마).
화면 코드에서 색 값을 쓰지 않는다. `Theme.of(context).colorScheme` 과 `context.tokens` (ThemeExtension)로만 가져온다.

## 원칙
- 바탕은 흰색. 초록은 주요 버튼 · 강조 글자 · 선택 표시에, 파스텔은 단어장 · 학습 방식 · 홈 카드 면에만.
- 화면 맨 위에 요약 카드 하나. 목록은 끝까지 닿는 흰 묶음(행 + 구분선, `AppTileGroup`) 또는 행마다 카드.
- 섹션: 작은 초록 제목 + 오른쪽 "전체 보기"(`AppSectionBand` · `SectionTitle`).
- 주요 버튼은 화면당 하나(높이 56), 보조는 선 버튼.
- 간격: 화면 좌우 20, 카드 사이 14, 카드 안 14~18. 정확한 값은 아래 "수치 규격".
- 원형은 진행 링 · 점 · 탭바 가운데 번역 버튼만. 나머지는 둥근 사각형.
- 다크 모드는 그림자를 빼고 표면 색 차이와 구분선으로 층을 나눈다.

## 색 토큰 (시안 "다크 모드 색 토큰")
| 시안 토큰 | 코드 | 라이트 | 다크 |
|---|---|---|---|
| --bg | `tokens.background` | `#FFFFFF` | `#121614` |
| --surface (카드) | `colorScheme.surface` | `#FFFFFF` | `#1B211E` |
| --surface2 (칸 · 입력) | `surfaceContainer` | `#F4F7F5` | `#242C28` |
| --line (구분선) | `outline` | `#E3E9E5` | `#2F3A34` |
| --text | `onSurface` | `#1C1C1C` | `#E8EEEA` |
| --sub (보조 글자) | `onSurfaceVariant` | `#757575` | `#9AA7A0` |
| --mute (흐린 글자) | `tokens.mute` | `#B5B5B5` | `#667169` |
| --accent (주색 글자) | `primary` | `#2F8A52` | `#5CC486` |
| --accent-fill (버튼 면) | `tokens.accentFill` (위 글자 `onTertiary` 흰색) | `#2F8A52` | `#3E9B5F` |
| --accent-bg (연한 초록 면) | `primaryContainer` | `#E3F4E8` | `#1F3A2B` |
| --danger / --danger-bg | `error` / `errorContainer` | `#B0473F` / `#FBE6E3` | `#F19A91` / `#3A2220` |
| --warn / --warn-bg | `tokens.warn` / `tokens.warnBg` | `#C4651A` / `#FBE6D6` | `#F2B27A` / `#3A2B1C` |
| --line2 (옅은 줄 구분) | `outlineVariant` · 네이티브 `brand_divider` | `#EEF1EF` | `#262F2A` |
| 고른 줄 면 (번역 결과 시트) | 네이티브 `brand_selected_row` (`--surface2`는 `brand_surface_muted`) | `#EBF6EF` | `#1D3025` |
| 헤더 · 탭바 선 | `barLineColor()` | `#DFE7E2` | outline |

## 파스텔 6색 (시안 "파스텔 색 지정", `context.tokens.pastel(AppPastel.x)`)
라이트는 135° 그라데이션 면 + 같은 색 그림자 두 겹(.18 / .45), 다크는 채도를 낮춘 어두운 면 · 그림자 없음. 면 위 글자는 `text` 색.
| 색 | 라이트 면 | 다크 면 | 글자 (라이트 / 다크) | 쓰는 곳 |
|---|---|---|---|---|
| mint | `#D3EFDB → #EEF9F1` | `#1F3A2B → #18271F` | `#2F8A52` / `#5CC486` | 홈 카드 · 영어/기본 단어장 · 카드 학습 |
| peach | `#FBDFCD → #FDF1E8` | `#3D2A1F → #2A1D15` | `#C4651A` / `#F2B27A` | 테스트 · 일본어 기본 단어장 |
| sky | `#D2E5F3 → #EEF6FB` | `#1F3347 → #16222F` | `#2F6AA3` / `#7DB6E6` | 짝 맞추기 · 오늘 표시 |
| lilac | `#E2D9F3 → #F4F0FB` | `#2D2742 → #201C30` | `#6C4FB0` / `#B9A6EA` | 떨어지는 단어 · 중국어 기본 단어장 |
| butter | `#F7EDC0 → #FCF8E3` | `#3A3418 → #28240F` | `#8A6D12` / `#E3CF6E` | 단어 조립 · 학습 목표 카드 |
| rose | `#F6D9DF → #FCEEF1` | `#3D2229 → #2B171C` | `#B0473F` / `#F19A91` | 단어 만들기 · 틀린 단어 표시 |
한 단어장 · 한 기능에는 한 색만. 목록에서 돌려 쓸 때 `AppPastels.cycle(i)`.

## 간격 토큰 (#88)
`AppTokens`의 상수만 쓴다. 숫자를 화면에 직접 적지 않는다.
| 토큰 | 값 | 용도 |
|---|---|---|
| space4 / 8 / 12 / 16 / 24 | 4 · 8 · 12 · 16 · 24 | 일반 gap · margin |
| pagePadding | 20 | 화면 좌우 여백 |
| rowPaddingH / V | 20 / 14 | 카드 안 목록 한 줄 패딩 · 구분선 들여쓰기 |
| cardListPaddingV | 6 | 목록형 카드 위아래 패딩 |
| sectionGap | 24 | 섹션 사이 |
| sectionTitleGap / Indent | 10 / 6 | 섹션 제목과 카드 사이 · 제목 들여쓰기 |

설정 항목에서 현재 값(`_Labeled.value`)은 제목 아래 줄에 둔다 (한 줄에 두면 긴 값이 제목을 민다).

## 모양 · 그림자
| 항목 | 값 |
|---|---|
| 카드 | 모서리 16 (`radiusCard`). 떠 있는 흰 카드(`AppCard.elevated`)는 짧은 그림자 `0 2 3 / .14` + `0 8 18 -2 / .20`(rgb 20,40,30) + 아주 옅은 테두리 |
| 파스텔 카드 | 모서리 16, 파스텔 면 + 같은 색 번짐 그림자 (`AppPastelCard`) |
| 버튼 | 모서리 14 (`radiusButton`), 높이 56. 칩 10 · 입력 12 · 아이콘 네모 12 · 토스트 · 안내 띠 8 · 확인창 12 · 시트 18 · 탭바 위 모서리 20 |
| 헤더 | 시안 `.abar`: 높이 64, 흰 바 + 아래 선 + `barShadow`(0 5 14 rgba(30,60,45,.13)), ‹ 뒤로가기 + 왼쪽 정렬 제목 17 굵게 + 오른쪽 동작. 그림자가 본문 위에 보이게 `AppHeaderColumn` 안 맨 위에 둔다. 단어장 탭은 바 안에 검색 칸 |
| 하단 탭바 | 높이 72, 아래에 붙은 흰 면, 위 모서리 20 + 위 선 + 위로 퍼지는 `barShadow` |
| 팝업 · 확인창 · 토스트 | `floatShadow` (라이트 0 8 22 / .28, 다크 검정 40%) |
| 다크 모드 | `cardShadow` · `barShadow`는 빈 목록 → 테두리로 층을 나눈다 (`tokens.usesBorders`). 카드 · 메뉴 · 떠 있는 칸의 테두리는 `--line`(`outline`, 보통 카드는 `cardEdgeColor`), 옅은 `--line2`는 카드 안 줄 구분에만 |

## 글자
시스템 기본 글꼴, 자간 0. 화면 · 컴포넌트는 숫자를 쓰지 않고 `AppType`(`lib/app/theme/app_type.dart`) 이름만 쓴다.
값은 시안 보드 CSS의 글자 크기에서 가져왔다. 읽어야 하는 글자는 11 이상, 10은 표시용.

| AppType | 크기 | 굵기 | 쓰는 곳 |
|---|---|---|---|
| tiny | 10 | 700 | 링 안 숫자(작은 링) · 작은 표시("자동" · "매일") · 광고 표시 |
| micro | 11 | 500 / 700 | 하단 탭 이름 · "N단어" · 작은 배지 |
| caption | 12 | 400 / 700 | 파스텔 타일 설명 · 설정 묶음 제목 · 시트 설명 |
| body | 13 | 400 / 700 | 줄 아래 설명 · 발음 · 초록 구역 띠 제목 · 학습 시작의 "변경" |
| bodyL | 14 | 700 | 단어장 줄 이름 · 검색칸 · 확인창 본문(400) |
| title | 15 | 400 / 700 | 본문 · 입력칸 · 설정 줄 제목 · 큰 버튼 |
| titleL | 16 | 700 | 단어 줄의 단어 · 학습 방식 타일 이름 · 시트 목록 제목 |
| appBar | 17 | 700 | 상단 바 제목 · 아래 시트 제목(800) |
| tile | 18 | 700 / 800 | 홈 바로가기 타일 · 확인창 제목 |
| featureTitle | 19 | 800 | 기본 제공 단어장 · 전용 번역 AI 제목 |
| heading | 20 | 800 | 학습 범위 개수 · 목록 큰 제목 |
| h1 | 24 | 700 | 화면 큰 제목 |
| headline | 28 | 800 | 온보딩 제목 · 단어 상세의 단어 |
| display | 30 | 800 | 오늘의 단어 |
| score | 38 | 700 / 800 | 테스트 문제 · 카드 뒷면 뜻 · 결과 점수 |
| hero | 44 | 800 | 카드 앞면 단어 · 연속 일수 |

## 수치 규격 (시안 보드)
화면 폭 390 기준. 코드 이름이 있는 것은 그 이름만 쓴다.

| 모서리 | 값 | 코드 |
|---|---|---|
| 작은 표시("자동") | 6 | `AppTag` |
| 토스트 · 안내 띠 | 8 | `radiusXs` |
| 칩 · 알약 버튼 | 10 | `radiusChip` |
| 아이콘 네모(작음) · 단계 버튼 | 12 | `radiusS` · `radiusInput` |
| 버튼 · 입력칸 · 단어장 네모 | 14 | `radiusButton` |
| 카드 · 파스텔 타일 | 16 | `radiusM` · `radiusCard` |
| 시트(예전) | 18 | `radiusSheet` |
| 탭바 윗모서리 | 20 | `radiusL` |
| 아래 시트 윗모서리 · 확인창 | 22 | `radiusBottomSheet` |

| 여백 | 값 | 코드 |
|---|---|---|
| 화면 좌우 | 20 | `pagePadding` |
| 입력 화면(단어 · 단어장 편집) 좌우 | 40 | `formInset` |
| 기본 간격 | 4 · 8 · 12 · 16 · 24 | `space4`~`space24` |
| 목록 줄 위아래 | 14 (단어장 선택 12, 학습 시작 10) | `rowPaddingV` |
| 카드 사이 | 14 | `cardGap` |
| 학습 방식 타일 사이 | 10 | — |

| 높이 · 크기 | 값 | 코드 |
|---|---|---|
| 상단 바 | 64 | `headerHeight` |
| 하단 탭바 | 72 | `bottomNavHeight` |
| 구역 띠 | 44 | `bandHeight` |
| 설정 줄 최소 | 54 | `rowHeight` |
| 큰 버튼 | 56 (하단 고정 영역 52) | `largeButtonHeight` |
| 입력칸 최소 | 48 | `AppTextField` |
| 학습 방식 타일 | 80 | — |
| 단어장 네모 / 링 | 52 / 42 (학습 시작 44 / 36) | `WordbookCard` |
| 아래 시트 손잡이 | 36 × 4 | 테마 `bottomSheetTheme` |
| 작은 링크의 › 아이콘 / 글자 사이 | 14 / 2 | `linkIconSize` · `linkIconGap` (`AppMoreLink`) |
| 접기 · 펴기 화살표 | 16 | — |
| 메뉴 | 폭 224, 줄 44, 모서리 14 | `AppMenu` |

| 그림자 | 값 (rgb 30,60,45) |
|---|---|
| 상단 바 | 0 5 14 / .13 |
| 흰 행 묶음 | 0 -2 6 / .05 + 0 8 20 / .14 |
| 하단 고정 영역 | 0 -5 14 / .13 |
| 입력칸 | 0 2 4 / .06 + 0 6 16 / .12 |
| 파스텔 타일 | 0 2 3 / .18 + 0 14 30 2 / .45~.50 (색별) |

## 아이콘
- Material Symbols **Rounded**, 선(채움 0) 아이콘. 패키지 `material_symbols_icons`, `Symbols.xxx_rounded`.
- 아이콘 배경이 필요하면 primaryContainer 원 위에 onPrimaryContainer 아이콘.

- 링크의 화살표는 글자 `›`가 아니라 아이콘(`AppMoreLink`, Lucide chevron 14)으로 그린다. 글자 `›`는 글꼴에 따라 아주 작게 보인다.

## 컴포넌트 (D-015)
Material 느낌을 줄이려고 앱 자체 컴포넌트를 `lib/core/ui/`에 두고 화면은 이것만 쓴다 (`import 'core/ui/ui.dart'`).
화면 코드에서 `AppBar` · `ListTile` · `FilledButton` · `TextButton` · `OutlinedButton` · `Switch` · `Chip` · `Slider` · `Radio`를 쓰지 않는다.

| 컴포넌트 | 모양 |
|---|---|
| `Pressable` | 누르면 97% 크기 + 살짝 흐려짐. 물결(ripple) 효과는 테마에서 끔 |
| `AppPage` · `AppHeader` | 배경 + 가운데 제목 헤더(왼쪽 뒤로가기, 오른쪽 동작 하나) + 스크롤 본문 |
| `AppBottomNav` | 아래에 붙은 흰 탭바(위 모서리 20, 높이 72) + 아이콘 · 글자, 고른 탭은 초록 + 위쪽 짧은 막대. `center`로 가운데 초록 원 버튼(번역 실행)이 바 위로 튀어나온다 |
| `AppButton` | `mutedLabel`은 확인창식 취소의 회색 글자. 모서리 14 · 높이 56. primary: 초록 면 + 흰 글자 / secondary: 1.5dp 초록 선 + 초록 글자 / danger: 빨간 면(지우기 확인) / tonal: 연한 회녹색 면(확인창 취소) / text |
| `AppIconButton` | 흰 원 + 1dp 테두리(기본), 초록 원(filled), 배경 없음(plain) |
| `AppCard` · `AppSection` | 16dp 흰 카드 + 1dp 옅은 테두리 / `.elevated` 떠 있는 카드(짧은 그림자) / `.flat` 평평한 구역 · 작은 섹션 제목 + 카드 |
| `AppSectionBand` · `AppTileGroup` · `AppPastelCard` | 화면 끝까지 닿는 회녹색 띠 + 초록 작은 제목 / 끝까지 닿는 흰 행 묶음(구분선, 짧은 그림자) / 파스텔 면 카드 |
| `AppListTile` · `AppDivider` | (아이콘 원 36 — 선택, 반복 목록엔 생략 가능) + 제목 + 회색 설명 + 오른쪽 값(primary) · › (`selected: true`면 ✓) / 가는 구분선 |
| `AppSwitch` | 알약 트랙(켜짐 primary) + 흰 손잡이 |
| `AppSegmented` · `AppChip` | 회색 트랙 안에서 고른 칸만 흰 알약으로(`enabled: false`면 흐리게 · 누를 수 없음) / 선택 시 primary 알약 |
| `AppSlider` · `AppProgressBar` | 가는 트랙(#E3EAE6) + 초록 채움 / 흰 원 손잡이(primary 테두리) |
| `AppSearchField` | 흰 둥근 창 + 1dp 테두리(포커스 시 primary) |
| `AppTextField` | 입력창 (흰 둥근 사각형 + 1dp 테두리). 기본 한 줄, `maxLines`로 여러 줄(예문). `obscure`로 API 키 등을 가린다. `onSubmitted`(완료 키) · `enabled`(false면 입력 불가) |
| `AppBadge` · `AppTag` · `AppStatusPill` · `StatusDot` | 작은 연두 배지 / 제목 옆 아주 작은 표시(10, 모서리 6) / 점 + 글자 알약 / 켜짐 점(accent) |
| `AppSettingRow` · `AppRowSection` · `AppPillButton` | 설정 줄(최소 54) / 띠 제목 + 흰 줄 묶음 / 줄 끝 알약 버튼 |
| `AppSheetTitle` · `AppSheetChoices` · `AppRadioDot` | 아래 시트 제목 17 · 800 / 고르는 줄 묶음 / 동그란 고름 표시 |
| `AppFloatingPreview` | 플로팅 버튼 크기 · 투명도 시트의 미리보기: 높이 110, 모서리 16, 어두운 면 오른쪽에 흰 원 버튼 |
| `AppFormLabel` · `AppBottomBar` | 입력 화면 칸 이름 / 위 선 + 위로 그림자가 있는 하단 고정 영역 |
| `AppMenu` · `showAppConfirm` | ⋮ 메뉴 / 가운데 확인창(모서리 22, 버튼 48) |
| `showAppDialog` · `AppDialogFrame` | 가운데 창 틀(확인창과 같은 모양, 내용 칸). 달력의 연 · 월 고르기(`showYearMonthPicker`: 연도 · 월 `AppWheel` 두 개. 기록 있는 달 민트 글자 · 없는 달 흐리게 · 못 고르는 달 더 흐리게, 거기서 멈추면 가장 가까운 고를 수 있는 달로)가 쓴다 |
| `AppWheelRow` · `AppWheel` | 위아래로 굴려 고르는 휠(5칸 220, 칸 44, 가운데 줄 `primaryContainer` 띠, 가운데 값 크고 굵게). 칸을 눌러도 가운데로 온다. "학습 시간" 목표 시트와 연 · 월 고르기가 쓴다 |
| `AppCheckDot` | 고른 것 표시: 초록 동그라미 + 흰 체크 |
| `IconBadge` · `AccentTitle` | 연한 초록 원 + 선 아이콘 / 한 단어 강조 제목 |
| `AppToast` | 짧은 결과 한 줄: 어두운 면(모서리 8) + 흰 글자 + 성격별 색 네모 아이콘(성공 초록 · 실패 빨강 · 안내 파랑). 탭바 위에서 올라와 2.5초, 한 번에 하나. 되돌릴 수 있는 삭제는 `actionLabel: 되돌리기` + `onAction`. SnackBar 금지 |
| `AppNotice` | 화면 안에 계속 보이는 안내 띠: 모서리 8, 연한 면 + 같은 계열 글자, (선택) 굵은 `title` + 설명. info(회녹색) · success(연한 초록) · warning(경고 면) · error(위험 면) |
| `AppEmptyState` | 빈 목록 · 검색 결과 없음: 연한 초록 원(44) 아이콘 + 제목 + (설명) + (동작 버튼) |
| `AppSpinner` · `AppLoadingRow` · `AppSkeleton` | 로딩: 1초 안에 끝나면 안 보임, 2초 넘으면 스피너(28, 초록 호) · 스피너 + 설명 칸, 용량이 있으면 `AppProgressBar`, 목록은 스켈레톤 막대 |
| `AppPopupMenu` | 정렬 · 필터용 알약 메뉴: 흰 알약(켜지면 primaryContainer) + 아이콘 + 글자 + 화살표, 누르면 흰 둥근 카드 목록 팝업(고른 항목에 체크) |
| `ExampleField` (vocabulary) | 뜻 칸 아래 들여 쓴 예문: "예문 추가" 칩 ↔ 여러 줄 칸 + × |
| `AppMoreLink` | 다른 화면으로 가는 작은 링크: 글자 12 + › 아이콘 14. `SectionLabel`의 동작도 이것을 쓴다(전체 보기 · 복습하기 · 단어장 · 목표 설정 · 변경) |
| `AppCentered` · `AppPage.placeholder` | 화면에 빈 상태만 있을 때 상단 바(와 띠 · 아래 단추)를 뺀 남은 영역의 정가운데. 긴 화면 중간의 구역(홈 · 단어장 탭 · 학습 기록)은 그 자리에 둔다 |
| `AppChoiceBar` | 같은 폭의 고르기 칸 한 줄(문의 종류): 고른 칸 초록 면 + 흰 글자 |
| `AppImageStrip` | 붙인 사진의 3:4 미리보기 타일 한 줄: 모서리 16 · 오른쪽 위 어두운 원 × · 빈 자리가 있으면 + 타일 |
| `AppFieldGroup` | 여러 입력칸을 한 카드에 구분선으로 묶고 마지막 줄에 "+ 추가" (뜻 · 예문) |
| `AppChoiceSheetBody` | 고르는 아래 시트의 몸통: 스크롤 + 안전 영역만, 마지막 줄 아래 여백 없음 (D-087) |
| `AppAddChip` | 작은 "+ 발음" 칩(옅은 회색 알약 + 연두 + 아이콘). 눌러서 선택 항목 입력칸을 펼칠 때 |
| `AppScrollBar` | 가로 스크롤 아래의 잡기 쉬운 막대(트랙 8dp · 막대 12dp, 끌기 · 트랙 누르기). 넘칠 때만 보인다 |
| `ShakeEffect` · `PopEffect` · `BurstLayer` | 게임 효과: 좌우 흔들림(오답 · 목숨 잃음) / 커졌다 돌아오는 팝(점수 · 콤보) / 부서지는 조각(맞힘 · 결과 축하). 의존성 없이 Flutter 애니메이션만 |
| `showAppConfirm` | 되돌릴 수 없는 동작 전 확인창: 가운데 흰 창(모서리 12) + 제목 + 설명 + 버튼 2개(왼쪽 취소 · 오른쪽 확인, `destructive: true`면 빨간 확인). 뒤는 rgba(15,31,26,.45) 막. AlertDialog 금지 |

## 알림 · 시스템 메시지 (D-061)
메시지는 **성격과 지속 시간**으로 고른다. 같은 상황은 같은 모양을 쓴다.
| 상황 | 쓰는 것 |
|---|---|
| 방금 한 동작의 결과(저장 · 삭제 · 실패), 잠깐 알리면 끝 | `AppToast` (Flutter) / `OverlayToast` (오버레이) |
| 화면에 남아 있어야 하는 안내 · 검증 결과 · 입력 오류 | `AppNotice` |
| 목록이 비었거나 검색 결과가 없음 | `AppEmptyState` |
| 되돌릴 수 있는 삭제 | `AppToast` + 되돌리기 (확인창 쓰지 않음) |
| 되돌릴 수 없는 동작 확인 | `showAppConfirm` (지우기는 `destructive: true`) |
| 값 하나의 상태(받기 실패 등) | 목록 줄의 상태 글자(error 색) |
- 문구는 "~했어요 / ~해 주세요" 해요체 한 문장. 원인과 해결을 함께 말한다(예: "받지 못했어요. 인터넷 연결을 확인해 주세요").
- 오류는 error 색 아이콘으로만 구분하고 배경 전체를 빨갛게 칠하지 않는다(알림은 흰 바탕 유지).
- 시스템 `SnackBar` · `AlertDialog` · 안드로이드 `Toast`는 쓰지 않는다. 오버레이 위 짧은 안내는 `OverlayToast`(흰 알약 + 초록 그림자 + 아이콘, 터치 통과, 3.2초).
- 상시 알림(포그라운드 서비스, NA-03)은 시스템이 그리므로 모양은 못 바꾼다: 브랜드 작은 아이콘 + primary 강조색, 제목 + 한 줄 설명, "중지" 동작 하나, 조용한 채널(IMPORTANCE_LOW, 소리 · 진동 없음). 문구는 해요체.

## 화면 구조
하단 탭 4개: **홈 · 단어장 · 기록 · 설정** (`lib/app/app_shell.dart`, #188). 언어 · 모델 관리(`/languages`)는 설정에서, 대상 언어 선택 · 앱 정보 · 단어장 안쪽 화면은 탭 위로 덮어 연다. 탭 위로 여는 시트는 `useRootNavigator: true`.

### 홈 (D-016, 새 시안 D-074)
캡처 범위는 플로팅 버튼 메뉴에서 고르므로 홈에 두지 않는다.
1. 학습 기록(화면 끝까지, 아래 선): 초록 작은 제목 + "단어장 ›", 연속 일수(44 굵게) + 외운 비율 링, "외운 단어 n / m" · "내 단어장 1위", 주간 칸 7개(공부한 날 민트 면, 오늘 경고색 테두리 + 불꽃, 옆으로 넘기면 이전 주)
2. 오늘의 단어: 떠 있는 흰 카드(모서리 12)
3. 파스텔 바로가기 2×2: 학습 시작(복숭아) · 단어장(버터, 학습 목표가 생기면 학습 목표로) · 캡처 모드(민트) · 언어 · 모델(라일락)
4. 최근 기록: 끝까지 닿는 흰 묶음, 3줄
- 번역 시작/중지는 하단 탭바 가운데 "번역" 버튼 (권한이 빠져 있으면 권한 안내로).
- 시안의 광고 배너 자리는 넣지 않는다. "모르는 단어"(틀린 횟수) 가로 카드는 Room v6(lastWrongAt) 뒤 기록 · 학습 목표 단계에서.

### 단어장 (새 시안)
- 목록: 검색 칸 → 전체 단어 카드(떠 있는 흰 카드) → "내 단어장" 묶음(파스텔 네모 52 + 이름 · 단어 수 · 정답률 + 외운 비율 링 36) → "+ 새 단어장". 색은 지금은 순서대로 돌려 쓰고(`AppPastels.cycle`), Room v6에서 단어장별 색을 저장한다.
- 상세: 민트 요약 띠 → 검색 · 정렬 · 필터 → "단어 N" 띠 → 단어 묶음(외운 단어는 연한 초록 면) → 아래 고정 "단어 추가 | 테스트 보기". 이름 변경 · 삭제는 ⋮ 메뉴.

### 기록 · 학습 목표 (새 시안, AD-23)
- 기록 탭: "학습 기록" + 오늘 달성률 → 달력 카드(날짜 원을 달성률만큼 연한 초록으로 채움, 오늘 테두리 · 고른 날 초록 면 · 그 날만의 목표 점) → 고른 날 목표 띠 + 목표 줄 → 번역 기록 미리보기 + 전체 보기.
- 홈 "주 고르기" 시트: 제목 + 안내 → 기록 탭과 같은 달력 카드(`GoalCalendar`, 월요일 시작, 보고 있는 주 7일 강조, 최근 8주만 선택).
- 학습 목표 설정: 안내 문구 → "매일 목표 · 자동 집계" 띠(이름 · 설명 · 목표치 · 스위치, 눌러서 목표치 시트) → "매일 목표 · 직접 체크" 띠(목표 · 빼기 · + 추가).

### 언어 탭
대상 언어 줄 → Wi-Fi에서만 받기 → 받은 언어 · 받을 수 있는 언어 목록(받기 · 삭제 · 진행률)

### 설정 탭
번역 엔진(라디오) · AI 번역 설정 → 캡처(기본 모드, 고정 영역 초기화) → 표시(결과 방식, 버튼 크기 · 투명도) → 앱 정보

### 온보딩
- 큰 제목(한 단어 강조) + 설명 + 하단 "시작하기 →" 흰 알약 버튼(그림자).

## 오버레이 새 시안 (#188)
- 색은 `res/values*/colors.xml`(`brand_*`)이 Flutter 토큰과 같은 값. 다크 주색은 오버레이가 면 · 글자에 함께 쓰므로 버튼 면 색(#3E9B5F).
- 번역 결과(Overlay · OverlayPara): 아래 시트(위 모서리 22) · 머리 52(언어 방향 알약 / 전체 복사 36 · ×) · "번역 결과 N" 띠(`brand_surface_muted`) · 줄(좌우 20 · 위아래 14, 고름 원 22, 번역문 17 굵게 + 원문 12 회색, 고른 줄 `brand_selected_row`) · 아래 "단어 저장"(선) · "다시 번역"(채움) 높이 48 모서리 14.
- 플로팅 메뉴(Float*): 흰 카드(24) · 줄(아이콘 원 36 + 이름 15, 설정 메뉴는 오른쪽에 지금 값 13 초록 굵게).
- 오류 · 안내: 시트 대신 아래에 떠 있는 카드(좌우 12 · 아래 20 · 모서리 20 · 그림자): 색 네모 아이콘 44(경고 · 위험 · 하늘 · 버터 · 연한 초록) + 제목 15 굵게 + 설명 12.5 + 닫기.

## 오버레이 (네이티브, Compose — D-024)
색은 `res/values(-night)/colors.xml`(이 문서 토큰과 같음)을 `OverlayTheme.colors`로만 가져온다. 아이콘은 같은 Material Symbols Rounded 부분 글꼴(D-025).
- 플로팅 버튼: 흰 원 52dp + 초록 그림자, 현재 모드 아이콘 primary. 번역 중에는 둘레에 도는 호(primary, 바탕 링 primaryContainer). 끄는 동안 108%.
- 닫기 영역: 아래 가운데 흰 원 60dp + ×, 버튼이 들어오면 primary로 채워지고 120%.
- 모드 메뉴: 버튼 옆 흰 카드(24dp) + 그림자, 줄마다 아이콘 원 + 이름. 고른 모드는 primaryContainer 줄, 준비 중인 모드는 흐리게 + "준비 중".
- 결과 시트는 위 "오버레이 새 시안"을 따른다. 어두운 막(scrim) 위에 화면 75%까지. 결과가 없으면 시트 대신 떠 있는 안내 카드.

| 오버레이 컴포넌트 (`overlay/OverlayComponents.kt`) | 모양 |
|---|---|
| `Modifier.pressable` | Flutter `Pressable`과 같음 (97% + 흐려짐, 물결 없음) |
| `PillButton` | primary 초록 알약 + 빛 / secondary 연한 배경 알약 |
| `PlainIconButton` | 배경 없는 원형 아이콘 버튼 |
| `OverlayBadge` · `SymbolBadge` | 연두 배지 / 연한 초록 원 + 선 아이콘 |
| `OverlayToast` · `ToastPill` | 흰 알약 + 초록 그림자 + 아이콘 + 한 줄(최대 3줄). 아래 가운데, 터치 통과, 스스로 사라짐. 시스템 Toast 대신 (예: AI 실패 → ML Kit 대체 안내) |
- 원문 위치 덮어쓰기(NA-22)는 원래 화면에 맞춰야 하므로 이 팔레트를 강제하지 않는다.
- 다른 앱 위에 뜨므로 가독성 우선: 불투명 배경, 큰 글자, 빨리 닫힘.
