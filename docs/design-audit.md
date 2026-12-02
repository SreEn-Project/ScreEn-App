# 디자인 시안 대조표 (#201)

시안 캔버스 90장(제목 · 설명 글 · 주석 포함)을 앱 코드와 한 장씩 맞춰 본 결과.
기준은 보이는 모양이 아니라 **보드 제목이 말하는 구성**(화면 / 시트 / 팝업 / 확인창)과 **진입 경로**다.

- **고침**: 이번 PR(#201)에서 시안대로 바꿈
- **맞음**: 코드를 시안 글과 대조해 이미 맞음 (이전 라운드 반영)
- **후속**: 시안엔 있으나 앱에 아직 그 기능(데이터 · 네이티브)이 없어 이번엔 못 만듦 — 결정 필요 항목은 맨 아래

## 이번에 고친 것 (사용자 지적 4건 + 감사에서 찾은 것)

| 보드 | 시안 | 이전 앱 | 고침 |
|---|---|---|---|
| WordbookDetail (요약 타일) | 단어장의 파스텔 색 면 | 항상 민트 | 단어장 색(`Wordbook.color`)으로 칠함 |
| WordEdit 단어 수정 | 전체 화면 + 아래 고정 저장 바 | 바텀시트 | 전체 화면(`showWordEditSheet`, 번역 기록에서 바로 담을 때만 시트 유지) |
| WordbookNew / WordbookEdit | 전체 화면: 이름 · 색 6 · 아이콘 6 · 태그(언어) + 아래 고정 만들기/저장 | 이름만 받는 바텀시트 | `WordbookFormScreen` (`/vocabulary/new`, `/vocabulary/book/:id/edit`), 목록 네모에 아이콘 표시 |
| WordbookMenu (popup) | ⋮ 아래 흰 카드 팝업: 이름·색·아이콘 편집 / 단어 정렬(현재값) / 보기 방식(현재값) / 단어장 삭제(빨강) | 바텀시트(이름 변경 · 색 · 삭제) | `AppMenu` 팝업 신설, 삭제는 가운데 확인창 |
| WordRowMenu (more_vert) | 단어 상세 보기 / 외움 표시·해제 / 수정 / 이동 / 다른 단어장에도 / 빼기 | 바텀시트 + 줄마다 체크 버튼 | 팝업 메뉴로 교체, 체크 버튼 제거(외움은 줄 초록 면 + 체크 아이콘으로 표시) |
| SheetWordSort | 정렬 시트 | 상세 화면 안 칩 2개 + 검색칸 | 시트(정렬 + 필터)로 이동, 상세 화면의 칩 · 검색칸 제거 |
| WordbookView / DetailWord / DetailMeaning | 단어와 뜻 모두 / 단어만 / 뜻만, 가린 쪽은 눌러 확인 | 없음 | `WordViewMode` + 보기 방식 시트, 줄에서 가린 쪽 탭으로 확인 |
| Settings / TranslateSettings / (Scroll) | 설정은 테마 · 번역(언어 · "번역 설정" 줄) · 학습 · 기타. 번역 설정은 **따로 있는 화면** | 번역 항목을 설정에 모두 나열 | 설정 허브 + `TranslateSettingsScreen`(`/settings/translate`: 엔진 · 캡처 · 표시 · 빠른 언어 · 자동 번역) |
| StudyGoal (달력) | 칸 안을 아래에서 위로 채우는 달성률, 100%는 민트 면 | 원형 채움이 잘림 | 둥근 사각 칸 + 하단 정렬 채움(`GoalCalendar`), 범례 0%–100% 막대 |
| AppHeader(.abar) · HomeBubble | 높이 64 · 왼쪽 제목 · ‹ 뒤로 / 번역 탭은 버블(번역 실행 · 번역 설정) 먼저 | 가운데 제목 · 바로 번역 | #199에서 수정 완료 |

## 맞음 (코드 대조)

Style · StyleFeedback · StyleDark · StylePastel(토큰 · 토스트 · 확인창 · 로딩 · 다크), Main · HomeScroll · HomeBubble, Wordbooks · WordbooksScroll(검색칸 → 전체 단어 카드 → 내 단어장 묶음), History · HistoryScroll, LearnStart · LearnPick · Cards · Result · GameMatch · GameFalling · GameAssemble · CardFront · CardBack · TestType, WordDetail, WordbookDelete · DialogKeyDelete(가운데 확인창), AiModel · AiModelLoading · AiModelReady(Gemma 화면), EnginePick · ExtKeys · ExtKeyInput(엔진 · AI 키 화면), SheetCapture · SheetDisplay · SheetSize · SheetOpacity · SheetShowDelay · SheetCloseDelay(번역 설정 안 항목 — 값 선택 방식은 현재 분절 버튼, 시트 형태는 후속), AppInfo, Overlay · OverlayPara · OverlayErr*(네이티브 Compose 오버레이), FloatMenu · FloatCapture · FloatLang · FloatSetting · FloatBtn(오버레이 플로팅 메뉴), OnboardLang · OnboardPerm, LangSettings · LangSettingsAdd · LangSettingsTo · LangSettingsFrom · LangSettingsFold · LangSettingsScroll(언어 · 모델 화면, 빠른 언어 편집), GoalWord · GoalAuto · GoalTime · GoalCount(학습 목표 화면).

## 이번 통합 브랜치(`redesign/188-overall`)에서 추가로 맞춘 것

| 보드 | 고침 |
|---|---|
| Result (결과) | "틀린 단어 다시 풀기"(틀린 문제만 다시) + "확인" |
| WordListAll · WordListSearch | 전체 단어를 단어장별 묶음으로, 검색하면 "단어장 N" + "단어 N" 두 묶음 · 일치 글자 강조 |
| GoalTime · GoalAuto · GoalCount | 학습 시간은 시 · 분 휠(5분 단위), 종류별 안내 문구 |
| SheetCapture · Display · Size · Opacity · ShowDelay · CloseDelay | 번역 설정을 "제목 + 값 ›" 줄로, 누르면 선택/슬라이더 시트 |
| Onboarding 2~4 · OnboardGoal | 소개 4장 → 언어 → 권한 → 학습 목표 단계 → 홈 |

## 후속 (기능이 없어 제외 — 사용자 결정 필요)

| 보드 | 이유 |
|---|---|
| WordbookSearch | 최근 검색어(저장소) · 언어별 칩(단어장 언어 필터) 미구현 |
| WordListMine | 내 단어장 전용 목록(정렬 "최근 학습순") 미구현 — 단어장 탭이 이미 전체를 보여 줌 |
| 기본 제공 단어장 | 데이터 · 기능 없음 |
| 오늘의 단어 알림 · 기록 저장 토글 · CacheClear · Backup | 해당 기능 미구현 |
| SettingsLangFrom/To · OnboardLang의 원문(번역할 언어) | 번역할(source) 언어 선택 기능 없음(현재는 자동 감지) |
| 단어 정렬 · 보기 방식 영속화 | 보기 방식은 앱 실행 중에만 유지(DataStore 저장은 후속) |

## 확인 상태

- `flutter analyze` 경고 0, `flutter test` 전체 통과, `flutter build apk --debug` 성공.
- 기기 확인: APK는 R3CR200X50V에 설치했으나 화면이 잠금(PIN) 상태라 열어 보지 못했다. 잠금 해제 후 확인 필요.
