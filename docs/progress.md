# 작업 기록

최신 항목을 위에 추가한다. 형식: 날짜 · 기능 ID · 한 일 · 남은 일.

## fix/NA-09-remaining: 덮어쓰기 막 색 되돌림과 낱말 단위 줄바꿈 (NA-22, 2026-12-30)
- 막 색 맞춤(D-105)을 지우고 검은 막 + 흰 글자로 되돌림(D-106, Q15). 한국어 번역문은 띄어쓰기에서 줄을 바꿈(Q16, `OverlayWrap.kt`).
- 확인: Android 단위 시험, 에뮬레이터 실제 오버레이 2화면. 남은 일: 폰, 막 품질 재측정. pubspec · Gradle · Manifest 변경 없음.

## fix/NA-22-overlay-fit: 덮어쓰기 잘림과 막 색 (NA-22, 2026-12-30)
- 막 배치를 순수 함수 `planOverlay`로 모아 겹침 · 잘림을 없앰(Q05). 원문 줄 수 · 가운데 정렬 · 세로쓰기를 결과 항목에 담아 정렬 · 줄 간격 · 글자 크기에 씀. 막 색은 원문 둘레의 바탕색을 따름(D-105).
- 확인: 에뮬레이터 조정용 네 조건에서 잘림 · 작은 글자 · 겹침 0%, 다른 지표 나빠짐 없음, Android 단위 시험 · 디버그 빌드 통과. 실제 오버레이로 흰 화면 · 말풍선 · 그러데이션 · 세로쓰기 화면을 찍어 봄(에뮬레이터).
- 남은 일: 폰, 확인용 자료, 가로 화면, 자동 번역 중 같은 화면에서 다시 그리지 않는지는 실제 오버레이로 미확인(항목 비교는 단위 시험). pubspec · Gradle · Manifest 변경 없음.

## fix/NA-10-language-detect: 언어 판별 (NA-10, 2026-12-30)
- 화면 다수 언어 참고(D-104), 주소 · 라틴 한 글자는 판별하지 않음.
- 확인: 에뮬레이터 조정용 틀린 줄 12.13% → 7.46%(자동 전체), CER 같음, Android 단위 시험 · 디버그 빌드 통과. 남은 일: 인도네시아어가 말레이어로 읽힘. 확인용 자료 · 폰은 미확인.

## fix/NA-09-grouping: 문단 묶기 (NA-09, 2026-12-30)
- `OcrBlockMerger`: 아래로 내려오는 글자의 높이를 감안(Q01), 가운데 정렬 문단 묶기(Q02).
- 확인: 에뮬레이터 조정용 묶기 F1 0.830 → 0.916(자동 전체), 지정 전체 0.870 → 0.950, 새 과묶음 0, `ScenarioBenchTest` 전후 같음, Android 단위 시험 통과. 확인용 자료 · 폰 · 실제 앱 화면은 미확인.

## fix/NA-26-auto-skip: 자동 번역이 화면 변화를 한 번 걸러 건너뜀 (NA-26, 2026-12-30)
- `TranslationPipeline.run`의 `SupervisorJob`이 완료되지 않아 부른 작업이 끝나지 않았다. `supervisorScope`로 교체.
- 확인: 에뮬레이터 회귀 시험(수정 전 실패 → 후 통과), Android 단위 시험 통과. 남은 일: 실제 오버레이 자동 번역 확인.

## chore/quality-baseline: 번역 품질 0단계 기준값 (NA-09 · NA-22, 2026-12-30)
- 시험용 이음새(글자 맞춤 계산, AI 실행기), 품질 측정 시험 · 채점 도구(`tools/quality/`), 에뮬레이터 기준값([quality-baseline.md](quality-baseline.md)), 문제 목록([quality-issues.md](quality-issues.md)). 앱 동작 변경 없음.
- 확인: analyze 0 · flutter test · Android 단위 시험 · 디버그 빌드 통과.
- 남은 일: 문제 목록을 Q09(자동 번역이 화면 변화를 건너뜀)부터 고친다. 폰 항목은 미확인.

## docs/agents-md: 디렉터리별 AGENTS.md (2026-12-29)
- 루트 · lib · pigeons · test · android(네이티브 패키지) · docs · tools · dist에 `AGENTS.md` 19개. 코드 위치 안내용이고 작업 규칙은 CLAUDE.md가 우선. `ios/`와 작은 말단 폴더는 만들지 않음. 코드 · 설정 변경 없음.
- 남은 일: 작성 중 확인된 규칙과 코드의 차이(색 하드코딩 3곳, Dart `shared_preferences` 사용, Hy-MT 출력 필터 · 말투 설정 미적용 등) 검토.

## redesign/188-overall: 시안 캔버스를 앱에 맞춤 (PR #205)
- 사용자 승인으로 캔버스 보드를 수정(33개) · 추가(ContactSending, YearMonthPicker)하고 canvas.json에 자리 · 메모를 더함. 지운 보드 없음.
- 반영: 작은 링크의 화살표 · 달력 제목, 단어장 상세 하단 바와 메뉴(단어장 수정 · 삭제), 새 단어장 아이콘 선택 없음 · 제목 "단어장 수정", 단어 수정(뜻 묶음 맨 아래), 사용할 엔진, 번역 설정의 자동 번역 비활성, 문의하기(답장 이메일 · 안내 · 스크린샷 타일 · 보내는 중), 언어 화면 용량 위치, 규칙 보드(작은 링크 · 빈 화면 · 가운데 창).
- 남은 일: 다크 모드 구분선(선택 대기), ExtKeys "고급 설정"(결정 대기). 빈 화면 전용 보드는 없고 규칙만 적음.

## redesign/188-overall: 달력 제목에서 연 · 월 고르기 (AD-23, PR #205)
- 달력(기록 탭 · 홈 "주 고르기" · 목표 설정)의 "2026년 12월" 제목을 누르면 가운데 창: 연도는 ‹ ›, 달은 12칸, 취소 / 확인. 확인창 틀을 `showAppDialog` · `AppDialogFrame`으로 떼어 같이 쓴다.
- 고를 수 있는 달: 기록 탭은 이번 달까지, 주 고르기는 넘겨 볼 수 있는 주가 있는 달만, 목표 설정은 목표가 오늘부터라 이번 달부터(미래 허용). 기록 탭 · 주 고르기는 기록이 있는 달이 민트색, 없는 달은 흐리게(그래도 고를 수 있다).
- 새 ARB: recordPickMonth · recordPrevYear · recordNextYear. 설정 파일 변경 없음. 테스트 `year_month_picker_test.dart`.
- 남은 일: 시안에 YearMonthPicker 보드 추가.

## redesign/188-overall: 단어장 아이콘 선택 안 함 · 상세 하단 고정 바 (AD-05, PR #205)
- 단어장 아이콘은 선택 사항: 고른 칸을 다시 누르면 해제, 새 단어장은 고르지 않은 채 시작. 아이콘이 없으면 목록 · 선택 화면에 색 네모만 보인다. 저장된 아이콘은 그대로다. DB의 icon 열은 원래 비울 수 있어 마이그레이션 없음.
- 단어장 상세의 "단어 추가" · "테스트 보기"를 `AppBottomBar`(좌우 20, 안전 영역 포함)로 묶어 고정. 단어가 없으면 테스트 보기는 비활성. 설정 파일 변경 없음.
- 확인: analyze 0 · flutter test 통과 · 디버그 빌드.
- 남은 일: 시안 WordbookNew · WordbookEdit · 단어장 상세 보드 반영.

## redesign/188-overall: 빈 상태를 남은 영역 가운데로 (FL-06, AD-05, AD-07, PR #205)
- 전체 단어 · 기본 제공 전체 보기 · 내 단어장(고르기) · 검색 결과 없음 · 빈 단어장 상세 · 카드 · 선 잇기의 "단어가 모자라요"를 `AppEmptyState` + `AppCentered`로. 번역 기록 · 언어 검색은 이미 가운데였고 같은 위젯으로 맞춤.
- 홈 · 단어장 탭 · 학습 기록처럼 긴 화면 중간 구역의 빈 상태는 그 구역 자리에 둠. 설정 파일 변경 없음.
- 확인: analyze 0 · flutter test 통과(가운데 정렬 테스트 추가).

## redesign/188-overall: 단어장 "수정"으로 문구 통일 (AD-05, PR #205)
- 단어장 상세 ⋮ 메뉴 "이름 · 색 · 아이콘 편집" → "단어장 수정", 화면 제목 "단어장 편집" → "단어장 수정"(영어는 "Edit wordbook"). 설정 파일 변경 없음.
- 남은 일: 시안 WordbookMenu · WordbookEdit 보드 문구(사용자 결정). "빠른 언어 편집"은 단어장이 아니라 그대로.

## redesign/188-overall: 받은 언어 용량 위치 (FL-05, PR #205)
- 언어 화면의 "받은 언어 용량"을 화면 맨 아래에서 받은 언어 목록 바로 밑으로 옮김(사용자 지시). 구역 순서(빠른 언어 → 받은 언어 → 받을 수 있는 언어)는 시안과 같다. 설정 파일 변경 없음.
- 남은 일: 시안 LangSettings 보드들은 용량 글이 아직 맨 아래(사용자 결정).

## redesign/188-overall: "전체 보기" 링크의 화살표 (FL-05, FL-06, AD-05, PR #205)
- 글자 `›`라 작게 보이던 것을 14 아이콘으로 바꾸고, 따로 만들던 링크를 `AppMoreLink` 하나로 합쳤다(홈 3곳 · 단어장 2곳 · 학습 기록 2곳 · 학습 시작 1곳). 설정 파일 변경 없음.
- 홈 "전체 보기"는 시안 Main 보드에 화살표가 없지만 다른 링크와 같게 붙였다. 홈의 "단어장 ›" · "복습하기 ›"는 보드가 글자 ›지만 아이콘으로 통일.
- 확인: analyze 0 · flutter test 통과 · 디버그 빌드.

## redesign/188-overall: 문의를 앱에서 바로 보내기 (FL-06, PR #205)
- Apps Script 웹 앱으로 전송하고 안 되면 메일 앱(D-094). 답장 이메일 칸, 개인정보 안내, 보내는 중 · 성공 · 실패 표시, 사진 압축, 횟수 제한. 스크립트와 설정 순서 문서 추가.
- 설정 파일 변경: `android/app/build.gradle.kts`(`buildConfig` 켜기, `CONTACT_ENDPOINT`), `android/.gitignore`(`contact.properties`), `android/contact.properties.example` 추가, Pigeon(`canSendOnline` · `sendOnline` · `OnlineInquiry`). Manifest 변경 없음.
- 확인: analyze 0 · flutter test 통과 · 네이티브 단위 테스트 256개 중 255개 통과(CancellableHttpTest 기존 실패 1개, GemmaModelManagerTest 제외) · Code.gs 로직을 Node 모의 환경에서 확인 · 화면 갈무리 · 디버그 빌드.
- 남은 일: 사용자가 스크립트 배포 → 주소를 `contact.properties`에 넣고 빌드 → 폰에서 실제 전송 확인. 시안 ContactFilled 보드 반영 여부.

## redesign/188-overall: 스크린샷을 붙인 문의 메일이 안 열리던 문제 (FL-06, PR #205)
- 원인은 `selector` + image/* 조합(D-093). 메일 앱을 찾아 그 앱들만 보여 주게 고치고, 메일 앱이 없으면 "주소 복사"를 준다.
- 설정 파일 변경: AndroidManifest `<queries>`에 `SENDTO mailto` · `SEND` · `SEND_MULTIPLE`(image/*) 추가. Gradle · Pigeon 변경 없음.
- 확인: analyze 0 · flutter test 통과 · 네이티브 단위 테스트 250개 중 249개 통과(CancellableHttpTest 기존 실패 1개, GemmaModelManagerTest 제외) · 디버그 빌드 · 폰 설치.
- 남은 일: 폰에서 스크린샷을 붙여 메일 작성 화면이 열리고 첨부가 들어가는지 확인.

## redesign/188-overall: 문의하기 스크린샷 미리보기 (FL-06, PR #205)
- 붙인 스크린샷을 타일로 보여 주고 하나씩 빼고 더한다. "n/3", 3장이면 추가 비활성. `AppImageStrip` 추가.
- 설정 파일 변경 없음.
- 확인: analyze 0 · flutter test 통과 · 화면 갈무리 · 디버그 빌드.
- 남은 일: 기기에서 사진 고르기 확인, 시안 ContactFilled 보드에 타일 반영 여부.

## redesign/188-overall: 자동 번역은 오버레이 표시에서만 (NA-26, FL-06, FL-07, PR #205)
- 다른 표시에서는 스위치 비활성 + 안내, 표시를 바꾸면 끄고 토스트, 예전 저장 값은 마이그레이션으로 끔, 목록 시트가 있는 동안 화면 감시 안 함(D-092).
- 설정 파일 변경 없음(Gradle · Manifest · Pigeon).
- 확인: analyze 0 · flutter test 통과 · 네이티브 단위 테스트 246개 중 245개 통과(CancellableHttpTest 기존 실패 1개, 컴파일이 안 되는 GemmaModelManagerTest 제외) · 디버그 빌드.
- 남은 일: 기기에서 목록 표시 · 덮어쓰기 전환과 자동 번역 확인. 시안 TranslateSettings 보드 반영 여부.

## redesign/188-overall: 문의하기 · 단어 입력 · 오버레이 손보기 (FL-06, AD-03, AD-05, AD-06, NA-18, NA-19, PR #205)
- 설정 → 기타 → 문의하기(메일 앱, D-085). 칩 위치(D-086), 고르는 시트 여백(D-087), 키보드 영문 고정 해결(D-088), 뜻 한 묶음(D-089), 번역 화면의 단어 담기 시트 통일(D-090), 오버레이가 앱 테마를 따름(D-091).
- 결과 자동 닫기 · 눌러서 닫기 설정 점검: 오버레이 표시에서만 적용(D-043~047과 일치, 코드 변경 없음).
- 설정 파일 변경: Pigeon(`ContactHostApi` · `setTheme`), AndroidManifest(첨부용 `FileProvider`), `res/xml/contact_file_paths.xml`.
- 시안 보드 6장 갱신(단어장 칩 5, SettingsScroll에 문의하기 줄).
- 확인: analyze 0 · flutter test 213 통과(1 건너뜀) · 네이티브 단위 테스트(기존 문제 2건 제외) · 디버그 빌드 · 폰 설치.
- 문의 받는 메일 주소를 `contactEmail`에 넣음.
- 남은 일: 오버레이 단어 담기 · 테마와 키보드의 기기 화면 확인, WordEdit 보드 반영 여부.

## 2026-11-30 · appBar 시안 맞춤 · 탭바 번역 버튼 버블 (이슈 #199, 브랜치 `fix/199-appbar-translate-bubble`)
- 헤더를 시안 `.abar`대로: 높이 64 · 흰 바 · 아래 선 + 그림자(본문 위에 보이게 `AppHeaderColumn`이 헤더를 마지막에 그림) · ‹ 뒤로가기 + 왼쪽 정렬 제목 17 굵게 + 오른쪽 동작. 단어장 탭은 바 안에 검색 칸(`AppHeader.custom`). 상태 표시줄은 투명 + 테마에 맞는 아이콘 색.
- 탭바 가운데 번역 버튼: 바로 실행하지 않고 어두운 막 + 버블 2개(번역 실행 · 번역 설정)를 먼저 띄운다 (시안 "홈 · 번역 탭 누르면 실행 · 설정 버블", D-076). 실행 중이면 "번역 끄기". 번역 설정은 설정 탭으로.
- 다른 세션이 시작한 버블 · 헤더 수정(app_shell · ARB 2줄 · 헤더 화면 9개)을 이어받아 마무리.
- 확인: analyze 0 · flutter test 통과 · 디버그 빌드 · **기기(R3CR200X50V) 설치 · 실행**: 기존 데이터 위에 업데이트 설치 후 단어장 · 기록 유지(v6 마이그레이션), 홈 · 단어장 · 단어장 상세 · 기록 · 설정 헤더, 번역 버튼 → 버블 → 번역 실행(화면 캡처 동의 창) · 번역 설정(설정 탭) 확인.

## 2026-11-30 · 새 시안 8단계: 온보딩 · 권한 (이슈 #188, 브랜치 `redesign/188-overall`)
- 온보딩 소개 3장: 수채화 번짐 원 위 흰 휴대폰 모형(글 줄 + 장마다 다른 파스텔 칸: 민트 · 하늘 · 라일락) → 큰 제목(28, 한 단어 초록) → 설명. 점은 왼쪽 정렬 · 초록, 좌우 여백 24.
- 권한: 줄마다 파스텔 네모 아이콘 + 이름 · 설명 + 오른쪽 알약 버튼(허용 / 허용됨).
- 변경: `onboarding_screen.dart` · `permission_screen.dart`. 설정 파일 변경 없음.
- 확인: analyze 0 · flutter test 통과 · 디버그 빌드.

## 2026-11-30 · 새 시안 7단계: 오버레이 번역 결과 · 오류 4종 (이슈 #188, 브랜치 `redesign/188-overall`)
- 네이티브 색 토큰(`res/values*/colors.xml`)을 새 시안 값으로: 주색 #2F8A52(다크는 버튼 면 #3E9B5F), 연한 초록 · 위험 면, 경고 · 하늘 · 버터 파스텔 추가. `OverlayTheme`에 같은 이름으로.
- 번역 결과 시트: 위 모서리 22, 맨 위 언어 방향 알약 + 엔진 배지 + "번역 결과 N", 번역문 17 굵게.
- 오류 · 안내(글자 없음 · 영역에 글자 없음 · 캡처 막힘 · 언어 모델 없음 · 네트워크 · 공간 부족 · 이미 대상 언어 · 그 밖 실패)는 시트 대신 아래에 떠 있는 작은 카드: 색 네모 아이콘(글자 없음 경고 · 캡처 막힘 위험 · 모델 없음 하늘 · 네트워크 버터) + 제목 · 설명 + 닫기. 뒤를 어둡게 하지 않는다.
- 변경: `ResultSheet.kt` · `OverlayTheme.kt` · `res/values/colors.xml` · `res/values-night/colors.xml` · strings(`result_count`, ko/en). Gradle · Manifest 변경 없음.
- 확인: Kotlin 컴파일 · 디버그 빌드 통과. 오버레이는 기기에서만 보이므로 사용자 확인 필요.
- 남은 일: 시안에 없는 사전 카드 · 영역 그리기 · 고정 영역 편집은 새 색 토큰만 따라감(모양은 기존 유지). 결과 시트의 "단어 저장 | 다시 번역" 버튼 배치는 기존 기능(복사 · AI 다시 번역 준비 중) 유지.

## 2026-11-30 · 새 시안 6단계: 설정 (이슈 #188, 브랜치 `redesign/188-overall`)
- `AppSection`을 새 시안의 설정 묶음으로: 화면 끝까지 닿는 회녹색 띠 제목 + 흰 행 묶음(짧은 그림자). 설정 · 언어 화면이 함께 바뀐다(두 화면은 좌우 여백 0).
- 설정에 "학습" 묶음(학습 목표 → 목표 설정) 추가, 테마는 묶음 안 분할 버튼.
- 변경: `core/ui/app_page.dart`(AppSection), `settings_screen` · `language_models_screen`. 설정 파일 변경 없음.
- 확인: analyze 0 · flutter test 통과 · 디버그 빌드.
- 남은 일: 시안의 "오늘의 단어 알림 · 기록 저장 · 캐시 정리 · 백업" 행은 기능이 없어 넣지 않음. 번역 언어 쌍 카드(번역할 언어 | 번역될 언어)는 다음에.

## 2026-11-30 · 홈 학습 목표 · 모르는 단어 · 단어장 색 (AD-23, 이슈 #188, 브랜치 `redesign/188-overall`)
- 홈 버터 타일을 "학습 목표"로(오늘 n/m 달성 + 가는 막대, 목표가 없으면 목표 설정으로). 홈에 "모르는 단어" 가로 카드(장미 배지 "n번 틀림" · 단어 · 발음 · 뜻, 누르면 단어 상세, "복습하기"는 학습 시작).
- 단어장 ⋮ 메뉴에 "색 바꾸기"(파스텔 6색 시트) → 목록 네모 색이 저장값으로.
- 변경: `home_screen` · `wordbooks_screen` · `wordbook_detail_screen` · `vocabulary_sheets` · `wordbooks_view_model`, 새 `wrong_words_view_model` · `todayGoals` provider, ARB 6개. 설정 파일 변경 없음.
- 확인: analyze 0 · flutter test 통과 · 디버그 빌드.

## 2026-11-30 · 새 시안 5단계: 기록 · 학습 목표 화면 (AD-23, 이슈 #188, 브랜치 `redesign/188-overall`)
- 기록 탭을 새 시안대로: "학습 기록 · 오늘 목표 n% 달성" + 한 달 달력(날짜 원이 목표 달성률만큼 채워짐, 오늘 테두리 · 고른 날 초록 · 그 날만의 목표 점) → 고른 날 목표 띠("m/n 달성 · 목표 설정 ›") + 목표 줄(자동 목표 막대 · custom 체크 · 이 날 목표 추가) → 번역 기록 미리보기 5줄 + "전체 보기"(기존 번역 기록 화면, `/translations`).
- 학습 목표 설정(`/goals`): 자동 집계 3개(외운 단어 · 학습 시간 · 학습 횟수, 스위치 + 목표치 시트 −10/−/+/+10) · 매일 직접 체크 목표(추가 · 빼기). 바꾼 값은 오늘부터.
- 홈 "최근 기록 · 전체 보기"는 번역 기록 전체로.
- 변경: 새 `study_goal/presentation`(view_models · widgets · screens 2개), `router.dart`(기록 탭 화면 교체, `/translations` · `/goals`), `home_screen.dart`, ARB 36개(ko/en), 위젯 테스트 2개 추가. pubspec · Gradle · Manifest 변경 없음.
- 확인: analyze 0 · flutter test 통과 · 디버그 빌드. 기기 확인은 사용자.
- 남은 일: 홈 학습 목표 타일 · "모르는 단어" 가로 카드, 단어장 색 고르기 UI.

## 2026-11-30 · Room v6 · 학습 목표 데이터 (AD-23, 이슈 #188, 브랜치 `redesign/188-overall`)
- DB v6 마이그레이션(열 · 표 추가만): 외운 · 틀린 시각, 단어장 색 · 아이콘 · 언어, 학습 목표 · 체크 · 날짜별 학습 시간 (D-075). 스키마 `6.json` 추가.
- Pigeon: `Wordbook`에 color · icon · language, `VocabularyHostApi.updateWordbookStyle` · `getRecentWrongWords`, 새 `StudyHostApi`(목표 조회 · 설정 · 체크, 날짜별 요약, 학습 시간 · 횟수 기록).
- Flutter: 새 기능 `features/study_goal`(domain · data · di), 단어장 도메인에 `WrongWord` · 색 필드 · 유스케이스 2개. 학습 시간은 `StudyTimeTracker`(앱 루트), 학습 횟수는 테스트 · 카드 · 게임 3종이 끝날 때 기록.
- 변경(네이티브): `HistoryDatabase.kt`(v6 · MIGRATION_5_6), `VocabularyDatabase.kt` · `VocabularyRepository.kt`, 새 `data/study/StudyDatabase.kt` · `StudyRepository.kt`, `HostApis.kt` · `Mappers.kt` · `AppGraph.kt` · `MainActivity.kt`, Pigeon 재생성. pubspec · Gradle · Manifest 변경 없음.
- 확인: analyze 0 · flutter test 통과(목표 계산 단위 테스트 4개 추가) · 디버그 빌드 통과. 네이티브 단위 테스트는 기존 `GemmaModelManagerTest`가 이 PC JDK에서 `com.sun.net.httpserver`를 못 찾아 컴파일되지 않아 돌리지 못했다(이번 변경과 무관). 마이그레이션은 기기에서 앱을 업데이트 설치해 확인 필요.
- 남은 일: 기록 · 학습 목표 화면, 홈 학습 목표 타일 · 모르는 단어 카드, 단어장 색 고르기 UI.

## 2026-11-30 · 새 시안 4단계: 학습 · 테스트 · 결과 (이슈 #188, 브랜치 `redesign/188-overall`)
- 학습 시작: 방식 5개를 파스텔 타일(카드 민트 · 테스트 복숭아 · 짝 맞추기 하늘 · 떨어지는 단어 라일락 · 단어 조립 버터, 흐린 큰 아이콘)로, 골라 두고 아래 "○○ 시작" 버튼으로 시작.
- 공통 학습 조각(study_widgets): 진행 막대 + "3 / 10" + 정답 수 한 줄, 문제는 민트 파스텔 블록(38), 정답 · 오답 면은 accent-bg / danger-bg, 결과 맨 위는 버터 파스텔 띠 + 큰 점수.
- 카드 학습: 앞면 민트 카드(모서리 24 + 번짐 그림자) · 뒷면 떠 있는 흰 카드, "아직 몰라요"는 새 `AppButton.dangerTonal`. 테스트 보기 행은 떠 있는 흰 행(모서리 14).
- 변경: `learning_start_screen` · `study_widgets` · `flashcards_screen` · `word_test_screen` · core `app_button`(dangerTonal), ARB 1개, 위젯 테스트 1개(타일 선택 후 시작). pubspec · Gradle · Manifest 변경 없음.
- 확인: analyze 0 · flutter test 통과 · 디버그 빌드. 기기 확인은 사용자.
- 남은 일: 시안의 "학습 범위(전체/일부)" · "단어 만들기" 타일은 기능이 없어 넣지 않음. 게임 3종 화면 안 세부 색은 공통 조각만 바뀜.

## 2026-11-30 · 새 시안 3단계: 단어장 (이슈 #188, 브랜치 `redesign/188-overall`)
- 단어장 목록: 검색 칸(전체 단어로) · 전체 단어 카드 · 내 단어장 묶음(파스텔 네모 + 외운 비율 링) · 새 단어장 줄. 이름 변경 · 삭제는 상세의 ⋮ 메뉴로 옮김.
- 단어장 상세: 민트 요약(링 + 정답률 + 외운 단어) · 검색 · 정렬/필터 · "단어 N" 띠 · 끝까지 닿는 단어 묶음(외운 단어는 연한 초록 면) · 아래 "단어 추가 | 테스트 보기".
- 전체 단어 · 단어 상세: 끝까지 닿는 행, 단어 상세 맨 위 민트 카드, 출처는 배지.
- 변경: `wordbooks_screen` · `wordbook_detail_screen` · `all_words_screen` · `word_detail_screen` · `wordbook_card` · `word_card` · `vocabulary_sheets`(`showWordbookMenuSheet`), ARB 4개(ko/en), 위젯 테스트 3개 갱신(메뉴 경로 · 버튼 찾기). pubspec · Gradle · Manifest 변경 없음.
- 확인: analyze 0 · flutter test 통과 · 디버그 빌드. 기기 확인은 사용자.
- 남은 일: 기본 제공 단어장 가로 카드(기능 없음) · 단어장 색 지정(Room v6 color 컬럼 뒤).

## 2026-11-30 · 새 시안 2단계: 홈 (이슈 #188, 브랜치 `redesign/188-overall`)
- 홈을 시안대로: 학습 기록(연속 일수 · 비율 링 · 주간 칸) · 오늘의 단어 카드 · 파스텔 바로가기 2×2 · 최근 기록 묶음. 번역 시작/중지는 탭바 가운데 버튼(D-074).
- 변경: `home_screen.dart`(새로 씀), `app_shell.dart`(가운데 번역 버튼, 권한 확인), `word_of_the_day_card.dart`, 새 `AppProgressRing`(core/ui/app_loading.dart), ARB 9개(ko/en) + 생성 코드. pubspec · Gradle · Manifest 변경 없음.
- 확인: analyze 0 · flutter test 통과 · 디버그 빌드. 기기 확인은 사용자.
- 남은 일: "모르는 단어" 가로 카드 · 학습 목표 타일은 Room v6 이후.

## 2026-11-30 · 새 시안 1단계: 공통 토대 (이슈 #188, 브랜치 `redesign/188-overall`)
- 새 시안(초록 주색 + 파스텔 6색)의 색 · 그림자 · 모서리 토큰과 공통 컴포넌트를 바꿨다 (D-073). 화면 배치는 다음 단계(홈 → 단어장 → 학습 → 기록 · 학습 목표 → 설정 → 오버레이 → 온보딩).
- 변경: `app/theme/app_colors.dart` · `app_tokens.dart` · `app_theme.dart`, 새 `app_pastel.dart`; `core/ui/` 카드 · 버튼(danger · tonal 추가) · 아이콘 버튼 · 헤더(64, 그림자) · 하단 탭바(아래에 붙은 바 + 가운데 버튼 자리) · 토스트(어두운 면 + 되돌리기) · 안내 띠(제목 · 경고) · 확인창(가운데 창, destructive) · 빈 상태 · 진행 막대, 새 `app_loading.dart`(스피너 · 로딩 칸 · 스켈레톤), `app_section.dart`(섹션 띠 · 행 묶음 · 파스텔 카드)를 새 토큰에 맞춤. 지우기 확인 3곳은 빨간 버튼. pubspec · Gradle · Manifest 변경 없음.
- 확인: analyze 경고 0 · flutter test 통과(메시지 테스트 갱신 · 되돌리기 · 취소 테스트 추가) · 디버그 빌드. 기기 확인은 사용자.
- 남은 일: 탭바 가운데 번역 버튼 연결(홈 단계), 화면별 시안 반영, 오버레이 Compose 토큰.

## 2026-10-06 · 로드맵 상태를 실제 구현에 맞게 갱신 (이슈 #116, 브랜치 `docs/116-roadmap-status`)
- 1단계 NA-04 · 05 · 09 · 10 · 18 · 19, FL-06 완료 처리. 3단계 NA-13 · 15 · 17, FL-10 완료, NA-14 · FL-12는 제거(D-048) 표시. 문서만 변경.

## 2026-10-06 · 번역 기록 상세 보기 (FL-13, 이슈 #113, 브랜치 `feat/113-history-detail-sheet`)
- 기록 카드(기록 화면 · 홈 최근 기록)에서 번역은 3줄, 원문은 2줄까지만 보이고 말줄임표로 줄인다. 카드를 탭하면 둥근 바텀시트가 열려 번역 · 원문 전체(선택 가능)와 언어 쌍 · 시각을 보여 주고, 각각 "복사" 버튼으로 클립보드에 복사한다 (누르면 "복사됨"). 삭제 버튼은 그대로 카드에서 동작한다.
- 변경: `features/history/presentation/widgets/history_detail_sheet.dart`(새 파일), `history_card.dart`(줄임 · 탭), ARB 4줄(ko/en) + 생성된 `lib/l10n/app_localizations*.dart`. pubspec · Gradle · Manifest 변경 없음. 시트는 앱 테마의 `bottomSheetTheme`(상단 28dp 라운드)를 그대로 쓴다.
- 확인: analyze 경고 0 · flutter test 통과(위젯 테스트 `history_detail_test` 추가) · 디버그 빌드 통과. 기기 확인은 하지 않음.

## 2026-10-06 · 구글 로그인 AI(Firebase AI) 엔진 제거 (NA-14, FL-12, 이슈 #110, 브랜치 `feat/110-remove-firebase-ai-engine`)
- 설정 화면 엔진 목록에서 "구글 로그인 AI" 항목을 없애고, 뒤의 미사용 코드 · 문구를 걷어냈다. ML Kit · 내 Gemini 키(BYOK)는 그대로다 (D-048).
- 변경: Pigeon `EngineType`(생성 코드 재생성) · Flutter `EngineType` · 설정 매퍼 · 라벨/아이콘 · 설정 화면 · `EngineViewModel` · ARB(ko/en, `engineFirebase*` · `engineNeedsLogin`) · 네이티브 `Engine` · `Mappers` · `TranslatorService` · 관련 테스트 · docs. pubspec · Gradle · Manifest는 건드리지 않았다 (Firebase 의존성은 원래 없었다).
- 확인: analyze · flutter test · 네이티브 단위 테스트 · 디버그 빌드 (결과는 PR). 기기 확인은 하지 않음 — 사용자가 확인.

## 2026-10-06 · 빠른 설정에 AI 번역 엔진 선택 (FL-06, NA-18, 이슈 #100, 브랜치 `feat/100-quick-ai-engine`)
- 플로팅 '설정' 버블에 "AI 번역: ML Kit/Gemini AI" 항목을 추가했다. 누르면 결과 닫기처럼 목록이 열려 ML Kit · Gemini AI를 바로 고른다 (탭 순환 아님). 저장은 앱 설정 화면과 같은 엔진 설정(DataStore `engine`)이라 서로 맞는다.
- Gemini API 키가 없으면 Gemini AI 줄은 비활성이고 "Gemini AI: 앱 설정에서 키 등록"으로 안내한다. 키 확인은 `ApiKeyStore`(Keystore)를 서비스가 `hasGeminiKey`로 넘겨 IO 스레드에서 읽는다. 설정에 있는 AI 관련 옵션은 엔진 선택뿐이라 이것만 넣었다.
- 변경: `overlay/OverlayController` · `QuickSettingChoices`(`engines()`, 단위 테스트 추가) · `service/TranslatorService` · 네이티브 strings.xml(ko/en). pubspec · Gradle · Manifest 변경 없음.
- 확인: analyze · flutter test · 네이티브 단위 테스트 · 디버그 빌드 통과. 기기 확인은 하지 않음.

## 2026-10-06 · 빠른 설정 선택을 목록 메뉴로 (FL-06, 이슈 #92, 브랜치 `feat/92-quick-settings-choice-menu`)
- #90의 탭 순환 방식이 불편해, 결과 닫기 · 새 번역 대기를 누르면 선택지 목록이 열려 바로 고르게 바꿨다. 현재 값이 표시된다. 자동 번역 토글은 그대로, 규칙(덮어쓰기에서만, 자동 번역 중 직접 닫기 제외)도 같다.
- 확인: analyze · test · 네이티브 단위 테스트 · 디버그 빌드 통과. 기기 확인은 하지 않음.

## 2026-10-05 · 빠른 설정에 결과 닫기 · 새 번역 대기 시간 (FL-06, NA-19, 이슈 #90, 브랜치 `feat/90-quick-settings-dismiss-wait`)
- 플로팅 '설정' 버블에 항목 2개 추가: ① 결과 닫기 — 눌러서 열리는 목록(바로 · 0.5초 · 1초 · 2초 · 직접 닫기)에서 고른다. 원문 위에 덮기 표시에서만 켜지고(아니면 흐리게), 자동 번역이 켜져 있으면 직접 닫기는 건너뛴다(D-047). ② 새 번역 대기 — 자동 번역이 켜져 있을 때만 나오며 바로 → 1 → 2 → 3초로 돈다.
- 기존 설정 키(`hideAfterInteractionMs`, `autoShowDelayMs`)를 그대로 써서 앱 설정 화면과 값이 같다. 순환 로직은 `QuickSettingChoices`(단위 테스트 있음). 문구는 네이티브 strings.xml(ko/en), 아이콘은 기존 글리프 재사용(글꼴 부분집합 유지).
- 확인: analyze · flutter test · 네이티브 단위 테스트 · 디버그 빌드 통과. 기기 확인은 하지 않음.

## 2026-10-04 · 자동 번역이 켜져 있으면 직접 닫기 사용 불가 (NA-19, FL-06, 이슈 #86, 브랜치 `fix/86-no-manual-close-with-auto`)
- 배경: #82(PR 83) 수정 뒤에도 실기기에서 직접 닫기 + 자동 번역은 닫은 뒤 재번역이 안 됐다 (시간 설정은 정상). 코드로 원인을 못 찾아 사용자 결정으로 조합을 막았다.
- 설정 화면: 자동 번역이 켜져 있으면 닫힘 시간 선택지에서 '직접 닫기'를 뺀다. 저장된 값이 직접 닫기면 즉시로 보인다.
- 네이티브: 자동 번역이 켜져 있으면 저장된 값이 직접 닫기여도 기본 시간(즉시)으로 쓴다 (저장 값은 그대로).
- 확인: analyze · test · 디버그 빌드 통과. 기기 확인은 하지 않음.

## 2026-10-04 · 자동 번역 + 직접 닫기에서 닫은 뒤 자동 번역 이어짐 (NA-19, 이슈 #82, 브랜치 `feat/82-auto-resume-after-close`)
- 원인: 사용자가 결과를 닫는 경로(버튼 탭 · 시트 닫기 · 뒤로 가기)가 모두 `dismissSheet()` = 결과 걷기 + 감시 중지라, 자동 번역이 켜져 있어도 닫으면 감시가 멈춰 다시 번역되지 않았다. (#80의 취소 · 화면 이동 중지와는 무관: 그 경로는 자동 번역 감시를 건드리지 않는다.)
- 수정: 사용자 닫기를 `closeByUser()`로 분리. 자동 번역이 켜져 있으면(절전 모드 아님) 결과만 걷고 `watcher.arm()`으로 막이 걷힌 화면을 새 기준으로 다시 잡아 이어 간다. 꺼져 있으면 기존대로 감시도 멈춘다. 새 번역 · 영역 선택 시작은 기존 `dismissSheet()` 그대로.
- 확인: analyze · test · 디버그 빌드 통과. 기기 확인은 하지 않음.

## 2026-10-03 · 번역 취소 · 화면 이동 시 중지 · 로딩 표시 · 깜빡임 (NA-12, NA-22, 이슈 #80, 브랜치 `feat/80-cancel-translate-loading-overlay`)
- 번역 중 버튼 탭 = 취소. 일반 번역도 캡처 뒤 화면이 움직이면 취소(자동 번역과 같은 규칙, D-045).
- 덮어쓰기: OCR로 찾은 글자 자리를 번역 전에 연한 초록 막으로 먼저 보여 주고 숨 쉬듯 깜빡여 로딩을 알린다. 끝난 블록부터 번역문으로 바뀐다.
- 검은 창 깜빡임: 중간 결과마다 막 창을 새로 만들던 것을 같은 창에서 내용만 바꾸도록 고쳤다(원인은 코드로 추정, 기기 확인 전).
- 변경: `overlay/OverlayController` · `OverlayResult`, `translate/TranslationPipeline`(`onPending`). pubspec · Gradle · Manifest 변경 없음.
- 확인: analyze · test · Kotlin 단위 테스트 · 디버그 APK 빌드 통과. 기기 확인 전 (취소 · 화면 이동 중지 · 깜빡임 · 로딩).

## 2026-10-03 · 닫힘 시간 안정화 · 닫힘 시간 · 자동 번역은 덮어쓰기에서만 (NA-19, NA-26, 이슈 #78, 브랜치 `feat/78-hide-overlay-only`)
- 원인: 덮어쓰기 막은 Android 12+에서 뒤 앱이 터치를 받도록 창 알파를 시스템 최대 불투명도로 낮춰 두는데, `OverlayWindow.setHidden(false)`가 알파를 1로 되돌려 한 번 숨겼다 다시 보이면(자동 번역 재번역 · 화면이 번역한 모습으로 돌아옴) 뒤 앱 터치가 막혔다. 처음 알파를 기억해 되돌리도록 고쳤다.
- 화면을 껐다 켜면 감시가 멈춘 채 다시 시작되지 않던 것을, 켜질 때 떠 있는 결과가 감시 대상이면 다시 시작하게 했다. 절전 모드에서도 닫힘 시간만 쓰는 덮기는 감시한다(자동 번역만 배터리를 위해 쉰다). 자동 번역을 쓰지 않을 때는 화면 확인을 250ms마다 해 반응을 빠르게 했다.
- 규칙 정리: **직접 닫기** = 화면 전체를 막고 사용자가 닫을 때까지(자동 번역이 꺼진 덮어쓰기), **닫힘 시간** = 막지 않고 화면이 움직이면 닫힘. 목록 · 문장(하단 시트)은 항상 막고 직접 닫는다 → #76의 '떠 있는 시트'는 걷어냈다.
- 닫힘 시간 설정은 결과 표시가 '본문 위에 표시'일 때만 활성(그 외엔 흐리게 · "본문 위에 표시에서만"). 자동 번역도 같은 조건에서만 켤 수 있다(화면 · 플로팅 메뉴 모두, 저장된 값은 유지).
- 변경: `overlay/OverlayWindow` · `OverlayController` · `ResultSheet`, `autotranslate/AutoTranslateTracker`, Flutter 설정 화면 · `AppSegmented(enabled)` · 자동 번역 ViewModel, ARB · strings.xml. pubspec · Gradle · Manifest 변경 없음.
- 확인: analyze · test · Kotlin 단위 테스트 · 디버그 APK 빌드 통과. 기기 확인은 아직.

## 2026-10-03 · 결과 레이어가 터치를 막지 않고 움직이면 닫힘 (NA-19, 이슈 #76, 브랜치 `feat/76-nonblocking-result-layer`)
- 기본값(조작 뒤 닫힘 시간 = 바로)에서 결과 목록 시트도 뒤 앱을 막지 않는다: 어두운 막 없이 시트 크기만 차지하는 창(`NOT_TOUCH_MODAL`)이라 시트 밖 터치는 아래 앱으로 간다. 화면이 움직이면 기존 감시(#35)가 시트를 숨긴다. 덮어쓰기(원문 위)는 이미 같은 방식이었다.
- 같은 시간 설정의 "안 숨김"을 **"직접 닫기"**로 바꿨다(값 `hideNever` 그대로): 이때는 예전처럼 막이 뒤 앱을 막고 X · 바깥 터치 · 뒤로 가기 · 플로팅 버튼으로만 닫는다. 설정 제목도 "…번역 결과를 닫기까지"로.
- 시트 안에서 스크롤해도 '화면이 움직임'으로 보지 않도록, 영역을 정하지 않았으면 시트가 덮지 않는 위쪽(화면 높이 6~24%)만 지문으로 본다.
- 변경: `overlay/OverlayController` · `overlay/ResultSheet`, ARB 문구(ko/en). pubspec · Gradle · Manifest 변경 없음.
- 남은 일: 기기 확인(스크롤하면 시트가 사라지는지, 시트 안 스크롤은 유지되는지, 직접 닫기 선택 시 막는지).

## 2026-10-03 · 번역이 끝나지 않는 문제 · 자동 번역 하단 시트 깜빡임 (NA-12, NA-26, 이슈 #74, 브랜치 `fix/74-translate-hang-sheet-flicker`)
- 증상 1: 번역이 안 끝나고 버튼의 도는 호(번역 중)가 계속 남는다. 원인(코드로 찾음, 기기 재현 전): 언어 모델이 없으면 Wi-Fi 전용(기본값)으로 내려받는데, Wi-Fi가 아니면 ML Kit 받기가 끝나지 않고 기다리기만 해 파이프라인이 영원히 멈춘다. 고침: `MlKitTranslationEngine`이 60초 안에 모델을 못 받으면 네트워크 실패(`TranslationError.Network`)로 알린다 → 결과 시트가 안내를 보여 주고 버튼이 풀린다. 받기는 ML Kit이 이어 가므로 다시 시도하면 이어서 받는다. 단위 테스트 1건 추가.
- 증상 2: 하단 시트로 결과를 볼 때 자동 번역 주기마다 깜빡임. 원인: 결과가 바뀌면 시트 창을 지우고 새로 만들어 올라오는 애니메이션이 다시 돈다. 고침: 하단 시트(목록)가 떠 있으면 창은 두고 내용만 바꾼다(`sheetOutcome` 상태). 번역 순간 캡처를 위해 잠깐 숨기는 것은 그대로다.
- 변경: `translate/MlKitTranslationEngine` · `overlay/OverlayController`. pubspec · Gradle · Manifest 변경 없음.
- 확인: `flutter analyze` 0 · `flutter test` · `gradlew testDebugUnitTest` · `flutter build apk --debug` 통과. 에뮬레이터 · 기기 확인 전.
- 남은 일: 기기에서 Wi-Fi 연결 상태로 모델을 받은 뒤에도 안 끝나면 logcat(`TranslationPipeline` · `ScreenTextRecognizer`)로 단계별 시간을 다시 본다.

## 2026-10-02 · 드래그 영역에서는 자동 번역 끄기 · 선택 불가 (NA-26, NA-16, 이슈 #71, 브랜치 `feat/71-auto-off-on-drag`)
- 규칙: 캡처 영역 종류가 드래그가 되면 자동 번역이 꺼진다. 드래그인 동안은 켤 수 없다 (버블 '설정' 메뉴와 앱 설정 화면 모두 비활성). 전체 화면 · 고정 영역은 그대로.
- 네이티브(`SettingsRepository`): `setCaptureRange(DRAG_REGION)`이 같은 편집에서 자동 번역을 끈다. `setAutoTranslate(true)`는 드래그면 무시. 읽을 때도 드래그면 자동 번역을 꺼짐으로 본다(이미 저장된 조합 보정). 오버레이는 설정 흐름을 그대로 받으므로 감시가 멈추고 버튼의 '자동' 배지도 함께 사라진다.
- 버블 메뉴: `MenuOption.enabled` 추가, 비활성 줄은 흐리게 하고 누를 수 없다. 문구 "자동 번역: 드래그 영역에선 사용 불가"(`overlay_setting_auto_translate_drag`).
- 앱 설정: `AutoTranslateSettings.available`(드래그면 false) → 스위치 · 항목 비활성, 설명이 안내 문구(`settingsAutoTranslateDragUnavailable`)로 바뀐다. 단위 테스트 2건 추가.
- 변경: `SettingsRepository.kt` · `FloatingButton.kt` · `OverlayController.kt` · `strings.xml`(영·한) · ARB(영·한) · 설정 화면 · 자동 번역 ViewModel. pubspec · Gradle · Manifest 변경 없음.
- 확인: `flutter analyze` 0 · `flutter test` · `flutter build apk --debug` 통과. 에뮬레이터 · 기기 확인 전.

## 2026-10-02 · 자동 번역 영역 변경 반영 · 버튼 '자동' 배지 (NA-26, NA-18, 이슈 #69, 브랜치 `fix/69-auto-area-change-badge`)
- 버그: 자동 번역을 켠 뒤 캡처 영역 종류(전체 · 드래그 · 고정)를 바꿔도 켤 때 쓰던 영역(`lastRegion`)으로 계속 번역됐다. 이제 영역 종류나 고정 영역이 바뀌면 이전 영역의 감시 · 결과를 걷고 영역을 비운다. 다음 버튼 탭이 새 영역 종류로 시작한다.
- 버튼: 자동 번역이 켜져 있으면 현재 영역 종류 아이콘 오른쪽 아래에 작고 둥근 "자동/Auto" 배지를 띄운다 (색은 오버레이 테마 primary · onPrimary).
- 변경: `overlay/OverlayController` · `overlay/FloatingButton` · `strings.xml` 영어 · 한국어 1줄. pubspec · Gradle · Manifest 변경 없음.
- 확인: `flutter analyze` 0 · `flutter test` · `gradlew testDebugUnitTest` · `flutter build apk --debug` 통과. 에뮬레이터 · 기기 확인 전.
- 참고: 열려 있는 옛 PR #9 · #30–#44는 develop과 충돌이 많아(30여 파일) 합치지 않았다. 사용자 결정 대기.

## 2026-10-02 · 빠른 언어 메뉴 재디자인 (NA-18, 이슈 #67, 브랜치 `feat/67-quick-language-header`)
- 플로팅 버튼 버블의 "빠른 언어"를 번역기 앱 모양으로 바꿨다: 위에 "원문 ▾ ⇄ 번역 ▾" 막대, 아래에 고정 높이 스크롤 목록(작고 둥근 알약 모양). 막대 한쪽을 누르면 그쪽이 선택 상태가 되고 목록에서 고르면 그쪽이 바뀐다. ⇄는 두 언어를 맞바꾼다(원문이 자동이면 비활성). 설계는 D-041.
- 변경: `overlay/FloatingButton`(`LanguageMenu` 새로 작성) · `overlay/OverlayController` · `strings.xml` 영어 · 한국어 1줄(맞바꾸기 설명). pubspec · Gradle · Manifest 변경 없음.
- 확인: `flutter analyze` 0 · `flutter test` · `gradlew assembleDebug testDebugUnitTest` 통과. 에뮬레이터 · 기기 확인 전.
- 다음: 플로팅 버튼 아이콘에 자동 번역 모드 배지.

## 2026-10-02 · 플로팅 버튼 자리 · 서비스 꺼짐 (NA-18, 이슈 #65, 브랜치 `fix/65-floating-button-placement`)
- 증상: 버튼이 놓은 자리에 안 머물고 알림(서비스)이 꺼진다. 기기 재현은 못 했고(에뮬레이터 확인 안 함) 코드에서 찾은 원인 후보를 막았다.
- 고침: (1) 놓은 자리(가장자리 · 높이 비율)를 SharedPreferences에 저장해 서비스가 다시 켜지거나 프로세스가 새로 떠도 같은 자리에 뜬다 (전엔 프로세스 메모리에만 있어 초기 위치로 돌아갔다). (2) 끌기가 시스템에 의해 취소(ACTION_CANCEL)되면 닫기 영역 위여도 서비스를 끄지 않는다. (3) 이미 도는 중에 모르는 명령이 오면 서비스를 끄지 않는다. (4) 화면 공유가 시스템에 의해 끝나 서비스가 꺼질 때 로그를 남긴다 (기기에서 원인 확인용: logcat `TranslatorService`).
- 가장자리에 붙는 동작은 설계대로 그대로다.
- 변경: `overlay/OverlayController` · `overlay/OverlayWindow`(ButtonGestures 취소 구분) · `service/TranslatorService`. pubspec · Gradle · Manifest 변경 없음.
- 확인: `flutter analyze` 0 · `flutter test` · `flutter build apk --debug` 통과. 기기 확인 전: 계속 꺼지면 logcat에서 "시스템이 화면 공유를 끝냈다"가 보이는지 알려 달라.

## 2026-10-02 · 빠른 설정 타일 (NA-25, 이슈 #63, 브랜치 `feat/63-quick-settings-tile`)
- 알림 패널의 "화면 번역" 타일로 번역을 켜고 끈다. 켜짐이면 타일이 활성, 꺼짐이면 비활성이며 부제가 켜짐 · 꺼짐 · 시작 중으로 바뀐다. 꺼진 상태에서 누르면 캡처 동의 창이 뜨고 동의하면 서비스가 시작된다(앱 화면과 같은 경로). 오버레이 권한이 없으면 앱을 열어 권한 안내로 보낸다. 실행 중에 누르면 서비스를 끈다.
- 네이티브: `service/TranslateTileService`(타일 갱신 · 탭 처리) · `service/TileAction`(탭 동작 결정, 안드로이드 무관). 설계는 D-040.
- 변경: Manifest(`TranslateTileService` 추가, BIND_QUICK_SETTINGS_TILE), `strings.xml` 영어 · 한국어 4줄. pubspec · Gradle 변경 없음.
- 확인: `flutter analyze` 0 · `flutter test` · Android 단위 테스트(`TileActionTest` 4개) · `gradlew assembleDebug` 통과. 기기 확인 전 (알림 패널 편집에서 타일 추가 → 탭).
- 남은 일: 보류 중인 AI 번역(3단계) · 단어장 · 서버를 제외한 명세 기능은 모두 구현됨.


## 2026-10-02 · 텍스트 선택 번역 (NA-24, 이슈 #61, 브랜치 `feat/61-text-selection-translate`)
- 다른 앱에서 글자를 고르고 메뉴의 "화면 번역"을 누르면 작은 팝업이 떠서 번역문을 보여 주고 복사할 수 있다. 캡처 권한 · 서비스 없이 혼자 돌고, 원문 언어는 ML Kit이 감지, 대상 언어는 앱 설정을 따른다. 번역에 성공하면 번역 기록(NA-23)에 남는다. 이미 대상 언어인 글 · 모델 없음 · 네트워크 실패는 결과 시트와 같은 문구로 안내한다.
- 네이티브: `selection/ProcessTextActivity`(뷰로 그린 팝업, 바깥 탭 · 닫기로 원래 앱 복귀) · `selection/SelectionTranslator`(엔진 호출 · 결과 분류, 안드로이드 무관). `ResultSheet`의 실패 문구 함수를 `translationFailureText`로 공개해 재사용.
- 변경: Manifest(`ProcessTextActivity` 추가, PROCESS_TEXT 인텐트 필터), `values/styles.xml`(`SelectionTheme` 투명 창), `strings.xml` 영어 · 한국어 2줄. pubspec · Gradle 변경 없음.
- 확인: `flutter analyze` 0 · `flutter test` · Android 단위 테스트(`SelectionTranslatorTest` 5개) · `gradlew assembleDebug` 통과. 기기 확인 전 (다른 앱에서 글자 선택 → 메뉴 "화면 번역").
- 남은 일: NA-25 빠른 설정 타일.

## 2026-10-02 · 앱 UI 다국어 점검 (FL-15, 이슈 #59, 브랜치 `feat/59-app-localization`)
- 점검 결과 Flutter 화면 문구(ARB 한국어 · 영어, `flutter gen-l10n`)와 네이티브 문구(`values/strings.xml` 영어 + `values-ko`)는 앞선 작업에서 이미 모두 옮겨져 있었다. 화면에 남은 한글 · 영어 하드코딩 없음 (남은 한글은 로그 · 개발자용 오류뿐). 언어 이름은 데이터라서 D-014대로 `SupportedLanguage`에 두고 화면 언어에 맞춰 보여 주며, 오버레이는 기기 로케일로 언어 이름을 만든다.
- 앱 화면 언어는 기기 언어를 따르고(한국어 · 영어 외에는 한국어), 명세에 없어 앱 안 언어 선택은 만들지 않았다.
- 새로 추가: `test/l10n_parity_test.dart` — ARB 영어 · 한국어 키 · 자리표시자, strings.xml 영어 · 한국어 이름 · 서식 자리표시자가 어긋나면 실패한다.
- 변경: 테스트 1개만. pubspec · Gradle · Manifest · 앱 코드 변경 없음.
- 확인: `flutter analyze` 0 · `flutter test` · `flutter build apk --debug` 통과. 기기 언어를 영어로 바꿔 보는 확인은 안 함.
- 남은 일: NA-24 텍스트 선택 번역 · NA-25 빠른 설정 타일.

## 2026-10-02 · 로컬 DB · 번역 기록 (NA-23, FL-13, 이슈 #57, 브랜치 `feat/57-translation-history`)
- 번역 결과가 기기의 Room DB에 저장되고, 기록 화면에서 목록 · 검색 · 한 줄 삭제 · 전체 삭제를 한다. 홈 "최근 기록"도 실제 기록(기간 필터 전체 · 오늘 · 이번 주, 최신 3개), "전체 보기"는 기록 화면(`/history`)으로 간다.
- 네이티브: `data/history`(`AppDatabase` · `HistoryDao` · `HistoryRepository`), `AppGraph.historyRepository`, Pigeon `HistoryHostApi` + `TranslationRecord`. `OverlayController`가 번역이 화면에 오를 때 `onTranslated`로 알리고 서비스가 저장한다. 설계는 D-039.
- Flutter: `features/history`(domain · data · di · `HistoryViewModel` · `HistoryScreen` · `HistoryCard`), 홈 최근 기록 연결, ARB 6줄, 테스트 `history_view_model_test`.
- 변경: Gradle(KSP 플러그인 · Room 2.8.5 의존성 · 스키마 내보내기), `android/settings.gradle.kts`, Pigeon 재생성. Manifest · pubspec 변경 없음.
- 확인: `flutter analyze` 0 · `flutter test` · Android 단위 테스트(`HistoryRepositoryTest`) · `flutter build apk --debug` 통과. 기기 확인 전 (번역 후 기록에 쌓이는지, 검색 · 삭제).
- 남은 일: FL-15 앱 UI 다국어 · NA-24 텍스트 선택 번역 · NA-25 빠른 설정 타일.

## 2026-10-02 · 온보딩 첫 실행 연결 · 정보 화면 실제 값 (FL-01, FL-14, 이슈 #55, 브랜치 `feat/55-onboarding-about`)
- 온보딩이 첫 실행에만 뜬다. `startLocationProvider`(router.dart)가 저장된 설정의 `onboardingCompleted`를 읽어 시작 화면(온보딩 / 홈)을 정하고, 앱은 그 값이 나올 때까지 빈 화면을 둔다. 설정을 못 읽으면 온보딩부터 보여 준다.
- 온보딩 마지막 페이지에서 고른 대상 언어는 `TargetLanguageViewModel`로 바로 저장(기본은 저장된 값 · ko), 시작하기를 누르면 `CompleteOnboarding`으로 완료 표시 후 권한 안내(FL-02, 이미 실제 권한 확인에 연결됨)로 간다. 권한 안내를 끝내기 전에 앱을 닫아도 온보딩은 다시 안 나오며, 권한이 없으면 홈이 권한 안내로 가는 버튼을 보여 준다.
- 정보 화면: 버전은 `package_info_plus`(about 기능에 domain/data/di 추가, `GetAppInfo`), 오픈소스 라이선스는 `showLicensePage`(버전 표시). 개인정보처리방침은 주소 미정이라 그대로 "준비 중".
- 변경: pubspec에 `package_info_plus` 추가. Gradle · Manifest · 네이티브 변경 없음. 온보딩 · 정보 화면 위젯 테스트 추가, 스크린샷 테스트는 실제 라우터로 열도록 정리.
- 확인: `flutter analyze` 0 · `flutter test` · `flutter build apk --debug` 통과. 기기 확인 전 (첫 실행 온보딩 → 재실행 시 홈 직행, 정보 화면 버전 확인).
- 남은 일: NA-23 로컬 DB + FL-13 번역 기록.

## 2026-10-02 · 표시 · 캡처 모드 설정 연결 (FL-07, FL-08, 이슈 #53, 브랜치 `feat/53-display-capture-settings`)
- 설정 화면의 기본 캡처 모드 · 표시 방식 · 버튼 크기 · 투명도 · 고정 영역 초기화가 화면 안 가짜 값이었다. `CaptureSettingsViewModel` · `DisplaySettingsViewModel`이 네이티브 설정(DataStore)을 읽고 쓴다. 캡처 모드 · 표시 방식은 플로팅 버튼 메뉴가 쓰는 값과 같아서 어느 쪽에서 바꿔도 서로 반영된다.
- 새 설정: 버튼 크기(40~72dp, 4단위, 기본 52) · 불투명도(30~100%, 10단위, 기본 100). 실행 중인 플로팅 버튼에 바로 반영: 크기가 바뀌면 `OverlayController.resizeButton`이 버튼 가운데를 유지한 채 창을 다시 키워 가장자리에 붙이고, 투명도는 컴포즈 알파(창 알파는 D-037대로 숨김 전용).
- 고정 영역 초기화: Pigeon `resetFixedRegion`이 저장된 영역을 지운다. `AppSettings.hasFixedRegion`으로 저장 여부만 알려 주고(영역 값은 네이티브 전용 유지), 없으면 버튼이 비활성이다. 지운 뒤 고정 영역 번역을 시작하면 영역을 새로 고르게 된다(NA-21).
- 변경: Pigeon `AppSettings`(buttonSizeDp · buttonOpacityPercent · hasFixedRegion) · `SettingsHostApi`(setButtonSizeDp · setButtonOpacityPercent · resetFixedRegion) + 재생성, Kotlin `Settings` · `SettingsRepository` · `OverlayController` · `FloatingButton`, Flutter 엔티티 · 유스케이스 3개 · ViewModel 2개 · 화면 · ARB 1줄 · 테스트. pubspec · Gradle · Manifest 변경 없음.
- 확인: `flutter analyze` 0 · `flutter test` · `flutter build apk --debug` 통과. 기기 확인 전 (버튼 크기 · 투명도가 실제로 바뀌는지 보면 된다).
- 남은 일: FL-01 · FL-14 → NA-23 · FL-13.

## 2026-10-02 · 번역 엔진 선택 저장 연결 (FL-06, 이슈 #51, 브랜치 `feat/51-engine-selection`)
- 설정 화면의 엔진 선택이 화면 안 가짜 값이었다. 새 `EngineViewModel`(`features/settings/presentation/view_models`)이 저장된 엔진(DataStore)을 읽고 쓴다. 홈의 엔진 표시도 같은 값.
- AI 엔진(Gemini · Firebase)은 보류라 비활성 유지. ViewModel `select`도 ML Kit 외에는 저장하지 않는다 (`selectable`).
- 네이티브: `TranslatorService.translationEngine(settings)`가 번역 때마다 저장된 엔진을 본다. 지금 구현된 엔진은 ML Kit뿐이라 AI 값이 저장돼 있어도 로그를 남기고 ML Kit으로 대체한다. 엔진이 추가되면 분기만 늘리면 된다.
- 변경: Kotlin `TranslatorService.kt`, Flutter 화면 2개 · ViewModel · 테스트 추가. pubspec · Gradle · Manifest · Pigeon 변경 없음.
- 확인: `flutter analyze` 0 · `flutter test` · `flutter build apk --debug` 통과. 기기 확인 전.
- 남은 일: FL-07 · FL-08 → FL-01 · FL-14 → NA-23 · FL-13.

## 2026-10-02 · 대상 언어 · 언어 모델 관리 실제 연결 (FL-04, FL-05, 이슈 #49, 브랜치 `feat/49-language-models`)
- 대상 언어: 선택 화면 · 홈 · 언어 탭이 `TargetLanguageViewModel`로 같은 값(DataStore)을 읽고 쓴다. 고르면 바로 저장하고 닫는다 (이전엔 화면 안 가짜 값).
- 언어 모델: 새 Pigeon `ModelHostApi`(받은 목록 · 받기 · 삭제). 네이티브 `LanguageModelManager`가 ML Kit `RemoteModelManager`로 처리. Flutter는 `features/models`(domain · data · di · `LanguageModelsViewModel`) 신설. 홈의 "모델 N개 준비됨"도 실제 값.
- Wi-Fi 전용: 설정 `wifiOnlyModelDownload`(기본 켬, DataStore 키 `wifi_only_model_download`)를 Pigeon `AppSettings` · 엔티티 · 유스케이스까지 추가. 번역 중 자동 내려받기(`MlKitTranslationEngine`)도 이 값을 받을 때마다 읽는다(`downloadPolicyProvider`).
- 진행률: ML Kit이 진행률 · 취소를 주지 않아 "받는 중"은 진행 중 표시(좌우로 오가는 막대)만 나온다. `AppProgressBar`의 `value`를 null 허용(진행 중)으로 확장. 실패하면 "받지 못했어요" 표시 후 다시 받을 수 있다.
- 변경: `pigeons/translator_api.dart`(+ 생성 코드 재생성), ARB(`modelsDownloading` 퍼센트 제거, `modelsDownloadFailed` 추가). 의존성 · Manifest 변경 없음.
- 확인: `flutter analyze` 0 · `flutter test` · Android 단위 테스트 · `flutter build apk --debug` 통과. 기기 확인 전 (실제 받기 · 삭제 · Wi-Fi 전용에서 모바일 데이터 실패).
- 남은 일: FL-06 엔진 선택 → FL-07 · FL-08 → FL-01 · FL-14 → NA-23 · FL-13.

## 2026-10-02 · 플로팅 버튼 자리 검은 네모 수정 (NA-18, 이슈 #47, 브랜치 `fix/47-black-square-flash`)
- 증상: 오른쪽 가장자리 버튼 자리에 버튼 대신 검은 네모가 순간 보인다.
- 원인: 캡처 때 버튼 창의 루트 뷰를 `INVISIBLE` ↔ `VISIBLE`로 바꿨다. 루트 뷰가 보이지 않으면 창의 서피스가 해제되고 다시 보일 때 새로 만들어져, 첫 프레임이 그려지기 전 버퍼가 검게 비친다 (버튼 창 크기 = 정사각형). 결과 창도 같은 방식이라 같은 위험.
- 수정: `OverlayWindow.setHidden()` 추가 — 창은 그대로 두고 창 알파를 0 ↔ 1로 바꾸고, 숨은 동안 `FLAG_NOT_TOUCHABLE`을 건다. 캡처는 숨긴 뒤 새 프레임을 기다리므로(`awaitFreshFrame`) 버튼이 찍히지 않는 것은 그대로. `OverlayController`의 뷰 가시성 호출 11곳을 교체. 설정 · 의존성 변경 없음.
- 기록: D-037. 기기 확인 전 (에뮬레이터 없음).

## 2026-10-02 · 인식 후처리 (NA-11, 이슈 #45, 브랜치 `feat/45-ocr-postprocess`)
- #44(`feat/43-incremental-ocr`) 위에 쌓았다 (merge 전). 문자 인식 결과의 흔한 오인식을 번역 전에 보수적으로 고쳐 오역을 줄인다 (translation.md 개선 계획 4번).
- `ocr/OcrPostProcessor.kt` 추가(순수 Kotlin) + `TranslationPipeline`에서 `OcrCleaner` 뒤 · `OcrBlockMerger` 앞에 호출. 규칙은 translation.md 참고. 설정 · 의존성 변경 없음.
- 테스트 `OcrPostProcessorTest` 추가. 고치지 말아야 할 것(mp3 · win10 · 주소 · 파일 경로 · Illinois · McIntyre · 한글 섞인 줄)도 검증.
- 한계: 1이 i인지 l인지는 알 수 없어 l로 본다(사전 단어는 예외). 영어만. 기기 실측 전.

## 2026-10-02 · 자동 번역 — 바뀐 영역만 다시 인식 (NA-11, 이슈 #43, 브랜치 `feat/43-incremental-ocr`)
- 자동 번역(`incremental`)에서 직전에 읽은 화면과 64×128 밝기 격자를 견줘 변한 칸 주변만 잘라 읽고, 안 바뀐 블록은 이전 결과를 쓴다. 바뀐 칸이 없으면 이전 결과 그대로. 순수 로직 `ocr/ChangedRegions.kt`(+ 테스트), 연결은 `ScreenTextRecognizer`.
- 통째로 읽는 경우: 기준이 없음 · 원문 언어 · 화면 크기가 달라짐, 40% 넘게 변함, 영역 7곳 이상 · 화면 절반 넘음, 블록 자리를 모름, 색을 뒤집어 읽은 화면. 수동 번역은 그대로 전체 인식.
- 변경: `ocr/ChangedRegions.kt` 추가, `ScreenTextRecognizer` · `TranslationPipeline`(recognize에 incremental 인자) · `TranslatorService` · `OverlayController`(자동 번역만 incremental). 설정 · 의존성 변경 없음.
- 확인: Android 단위 테스트 · `flutter analyze` · `flutter test` · `flutter build apk --debug` 통과. 기기 실측(번역 시간 로그의 ocr ms) 전.
- 남은 일: 기기에서 효과 측정, 인식 후처리(별도).

## 2026-10-02 · 번역 점진 표시 (NA-11, 이슈 #41, 브랜치 `feat/41-progressive-display`)
- 수동 번역이 모든 블록이 끝나야 뜨던 것을, 끝난 블록부터 먼저 보여 주고 마지막에 전체 결과로 바꾼다 (translation.md 개선 계획 2번).
- `TranslationPipeline`: `run(onPartial)` 추가, `translateAll(onProgress)`가 블록이 끝날 때마다 알림, `TranslationAssembler.assemblePartial`(안 끝난 블록은 뺌). `OverlayController.translate`가 부분 결과를 시트로 띄움. 자동 번역은 표시 시점 규칙(D-036) 때문에 제외.
- 테스트 2개 추가. analyze · test · debug 빌드 통과. 기기 확인 전 (블록이 많은 화면에서 먼저 뜨는지, 시트 교체 깜박임).
- 다음: 바뀐 영역만 다시 인식 → 인식 후처리.

## 2026-10-02 · 번역 기능 문서 (이슈 #39, 브랜치 `docs/39-translation-doc`)
- [translation.md](translation.md) 추가: 파이프라인 현황, 캐시 방침, 개선 계획. AI 번역은 API 키가 필요해 보류로 기록.
- 다음: 단계별 시간 측정 → 점진 표시.

## 2026-10-01 · 버블 — 이름표를 아이콘 옆(화면 안쪽)으로 (NA-18, 이슈 #37, 브랜치 `feat/37-bubble-label-side`)
- 이름표가 아이콘 아래 고정이라 버블끼리 겹침 → 이름표를 아이콘 옆에 둔다. 오른쪽 가장자리면 아이콘 왼쪽, 왼쪽 가장자리면 오른쪽.
- `FloatingButton.kt`: `BubbleRing` 칸을 아이콘 + 이름표 가로 배치로 바꾸고, 창 안쪽 폭에 이름표 폭을 더함 (`BUBBLE_LABEL_WIDTH_DP` 등). `OverlayGeometry.bubbleAngles` 아래 여유를 아이콘 기준으로 줄임.
- analyze · test · debug 빌드 통과. 기기 확인 전 (가장자리 양쪽, 위 · 아래 끝에서 이름표 겹침 · 잘림 확인 필요).

## 2026-10-01 · 자동 번역 — 표시 시점 · 숨김 일반화 · 블록 캐시 · 켜면 바로 번역 (NA-26, 이슈 #35, 브랜치 `feat/35-auto-show-delay-cache`)
- #34(`feat/33-auto-speed`) 위에 쌓았다 (스택 #24→#28→#30→#32→#34, 아직 merge 전). 설계는 D-036.
- **이전 번역 숨김**을 자동 전용에서 일반 옵션으로: 설정 "표시" 섹션으로 옮기고, 자동 번역이 꺼져도 덮어쓰기 결과에 적용(감시는 숨김만 하고 다시 번역은 안 함). 덮어쓰기 결과는 숨김이 켜져 있으면 터치를 통과시킨다.
- **자동 번역 설정은 "새 번역을 보여 줄 시점" 하나**(바로 / 1 · 2 · 3초): 번역은 화면이 멈추면 바로 시작하고, 올리는 것만 조작이 끝난 뒤 N초까지 미룬다 (그 사이 또 조작하면 취소). #34의 "다시 번역 속도"(확인 간격 · 대기 시간)는 없앴다. 확인 간격은 고정 0.5초(변화가 없으면 최대 1.5초).
- **블록 캐시**(`BlockCache`, 파이프라인): 원문 글자 기준으로 언어 감지 결과와 성공한 번역을 LRU(512개)로 기억해 안 바뀐 블록은 감지 · 번역을 건너뛴다. 설정 없음. 엔진 안에 있던 128개 캐시는 파이프라인 캐시로 합쳤다.
- **자동 번역 켜면 바로 번역**: 버블 메뉴에서 켜면 버튼을 한 번 누른 것처럼 바로 번역을 시작한다. 앱 설정 화면에서 켜면 우리 앱 화면을 찍게 되므로 시작하지 않고, 버튼을 누르면 그때부터 지켜본다.
- 바꾼 곳: Pigeon `AppSettings`(`autoCheckIntervalMs` · `autoSettleMs` · `autoHideMs` 제거, `autoShowDelayMs` · `hideAfterInteractionMs` 추가; 저장 키 `auto_hide_ms`는 그대로 이어받음), `AutoTranslateConfig`/Tracker/Watcher, `OverlayController`, 설정 화면 · 문구(ARB 한/영).
- 확인: flutter analyze 0 · flutter test 통과 · Kotlin 단위 테스트 통과(캐시 · 감시 · 표시 시점 신규) · debug APK 빌드. 기기 확인은 사용자 몫.

## 2026-10-01 · 자동 번역 설정 합치기 — "다시 번역 속도" 하나로 (NA-26, 이슈 #33, 브랜치 `feat/33-auto-speed`)
- #32(`feat/31-bubble-hover-select`) 위에 쌓았다 (스택 #24→#28→#30→#32, 아직 merge 전).
- 설정의 "화면 확인 간격"과 "조작이 끝난 뒤 대기 시간"이 헷갈려 **"다시 번역 속도"** 한 줄(빠르게 · 보통 · 절약 · 최대 절약)로 합쳤다. 설계는 D-035.
- 바꾼 곳: `AutoSpeed` 열거형(도메인), `ChangeAutoSpeed` 유스케이스(기존 `ChangeAutoCheckInterval` · `ChangeAutoSettle` 대체), ViewModel `setSpeed`, 설정 화면 · 문구(ARB 한/영). Pigeon · 네이티브 · 저장 키는 그대로.
- 확인: flutter analyze 0 · flutter test 통과 · debug APK 빌드. 기기 확인은 사용자 몫.

## 2026-10-01 · 버블 — 손가락 올리면 앞으로 · 끌었다 놓으면 선택 · 이름표 잘림 수정 (NA-18, 이슈 #31, 브랜치 `feat/31-bubble-hover-select`)
- #30(`feat/29-auto-translate-responsive`) 위에 쌓았다 (버블 코드가 아직 develop에 없음).
- 길게 누른 채 손가락을 버블 위로 옮기면 그 버블이 이름표와 함께 맨 앞으로 올라오고 커진다. 그 위에서 떼면 눌린 것으로 처리 (`ButtonGestures.onHold` · `onHoldRelease`, `OverlayGeometry.bubbleHit`, 판정 반경 34dp).
- 이름표 잘림: 버블 칸에 알파 < 1(눌림 0.85)을 주면 Compose가 칸 크기 오프스크린 레이어로 그려 칸보다 넓은 이름표가 잘렸다 → `graphicsLayer` + `CompositingStrategy.ModulateAlpha`로 바꾸고 눌림은 크기만 바꾼다.
- 확인: flutter analyze 0 · flutter test 통과 · Kotlin 단위 테스트(버블 위 판정) 통과 · debug APK 빌드. 기기 확인은 사용자 몫.
- 남은 일: 기기에서 ① 길게 눌러 손가락을 버블로 옮길 때 앞으로 올라오는지 ② 떼면 해당 메뉴가 열리는지 ③ 눌렀다 떼도 이름표가 안 잘리는지.

## 2026-10-01 · 자동 번역 반응성 — 이전 결과 숨김 · 바로 번역 · 번역 중 취소 (NA-26, 이슈 #29, 브랜치 `feat/29-auto-translate-responsive`)
- #28(`feat/27-settings-bubble`) 위에 쌓았다 (자동 번역 코드가 아직 develop에 없음). 설계는 D-034.
- 설정 "자동 번역"에 **이전 번역 숨김 시간**(바로 · 0.5 · 1 · 2초 · 안 숨김) 추가, **조작 뒤 번역까지 기다리는 시간**에 "바로" 선택지(0) 추가, 확인 간격에 0.5초 추가.
- 네이티브: `Settings.autoHideMs` + Pigeon `setAutoHideMs`, `AutoTranslateTracker`(`isStale` · `observe` · `onCanceled`, 대기 0 = 멈춘 걸 본 즉시), `AutoTranslateWatcher`(번역을 자식 작업으로 돌리며 계속 감시, 캡처 뒤 화면이 또 바뀌면 취소), `OverlayController`(낡은 결과 숨김 · 취소 시 복원).
- Flutter: `ChangeAutoHide` 유스케이스, 설정 화면 항목 · 문구(ko/en).
- 확인: flutter analyze 0 · flutter test 통과 · Kotlin 단위 테스트 통과(감시 취소 · 숨김 시험 추가) · debug APK 빌드. 기기 확인은 사용자 몫.
- 남은 일: 기기에서 ① 스크롤 뒤 이전 번역이 바로 사라지는지 ② 조작 직후 번역이 빨리 뜨는지, 번역 중 다시 스크롤하면 취소되고 멈춘 뒤 다시 번역되는지 ③ 발열 · 배터리 체감 (확인 간격을 줄여서 늘었을 수 있음).

## 2026-10-01 · 버블 메뉴에 '설정' 추가 (이슈 #27, 브랜치 `feat/27-settings-bubble`)
- 자동 번역 설정이 #24(`feat/23-auto-translate`)에만 있어 그 브랜치 위에 쌓았다. #24가 develop에 merge된 뒤 이 PR을 merge한다. 설계는 D-033.
- 길게 누르기 버블이 3개 → 4개(캡처 범위 · 결과 표시 · 빠른 언어 · **설정**). 설정 버블을 누르면 옵션 메뉴: 인식 언어(자동 · English · 한국어 · 日本語 · 中文)와 자동 번역 켜기 · 끄기.
- 네이티브: `Settings.sourceLanguage`(기본 `auto`, Pigeon 없이 네이티브 전용) + `SettingsRepository.setSourceLanguage`, `TranslatorService`가 문자 인식에 반영, `OverlayController` 설정 메뉴, `OverlayGeometry.bubbleAngles` 4개 · 반지름 96dp, `Symbol.SETTINGS`와 아이콘 글꼴 부분집합에 settings 글자 추가, 문구(ko/en).
- **기기 확인 후 수정**: 빠른 언어 메뉴를 두 열("번역할 언어"=인식 · "번역될 언어"=결과)로 바꾸고 고른 뒤에도 열어 둠. 설정 버블에서 언어 목록 삭제(자동 번역만). 버블 창에 바깥쪽 · 둘레 여백을 줘 눌림 · 90° 몰림에서 잘리지 않게 하고, 버블 그리는 순서(위쪽이 앞 · 누른 버블 맨 앞)로 이름표가 가려지지 않게 함. 덮어쓰기 번역문은 원문 크기(비율 허용 0.6~1.8배, 10~40sp)에 맞추고 가운데 정렬.
- 확인: flutter analyze 0 · flutter test 통과 · Kotlin 단위 테스트 통과 · debug APK 빌드. 기기 확인은 사용자 몫.
- 남은 일: 기기에서 ① 버블 4개가 겹치지 않는지(화면 위 · 아래 끝 포함) ② 인식 언어를 고정했을 때 인식이 나아지는지 ③ 앱 설정 화면에도 인식 언어를 노출할지 결정.

## 2026-10-01 · 자동 번역 (이슈 #23, 브랜치 `feat/23-auto-translate`, NA-26)
- (먼저 #20 · #22를 develop에 merge하고 그 위에서 땄다.) 설계는 D-032.
- 설정 탭에 "자동 번역"(기본 꺼짐 · 확인 간격 · 멈춘 뒤 대기 시간). Pigeon `AppSettings`에 `autoTranslate` · `autoCheckIntervalMs` · `autoSettleMs`와 setter 3개 추가 → Flutter 엔티티 · 매퍼 · 리포지토리 · 유스케이스 3개 · `AutoTranslateViewModel` · 설정 화면 섹션 · ARB(ko/en).
- 네이티브: `autotranslate/`(`FrameSignature` · `AutoTranslateTracker`(판단) · `AutoTranslateWatcher`(루프)), `ScreenCapturer.captureSignature`, `OverlayController`(자동 번역 호출 · 결과 창 숨김/교체 · 터치 통과 덮기 · 화면 꺼짐/절전 모드 시 중지), `Settings`/`SettingsRepository`(범위 보정).
- 확인: flutter analyze 0 · flutter test 통과(AutoTranslateViewModel 5개 추가) · Kotlin 단위 테스트(Tracker 12 · Watcher 5 추가) 통과 · debug APK 빌드. 기기 확인은 사용자 몫.
- 남은 일: 기기에서 ① 변화 감지 임계(`FrameSignature.CHANGE_RATIO`)가 알맞은지(헛번역 · 놓침) ② 덮기 막 터치 통과(Android 12+ 알파 보정)와 옅어지는 정도 ③ 열 · 배터리 체감 확인.

## 2026-10-01 · 글자 인식 실패 진단 · 보안 화면 판별 (이슈 #25, 브랜치 `fix/25-ocr-diagnostics`, NA-09 · NA-05)
- 증상: 구글 로그인 화면(영어 본문이 뚜렷)에서 고정 영역 모드(핀 아이콘)로 눌렀더니 '글자를 찾지 못했어요'. 설계는 D-033b.
- 코드로 확인한 것: 오버레이(시트 · 버튼)는 캡처 전에 숨기고 새 프레임을 기다려 찍는다 / 인식 · 정리 · 합치기 · 언어 판별 경로는 영어 본문을 버리지 않는다. 구글 로그인 · 결제 화면은 보안 창(FLAG_SECURE)이라, 시스템이 그 창만 검게 칠하고 상태 표시줄 등은 그대로 준다 → 기존 `isBlank`(표본 전부 검정)에 안 걸려 '글자 없음'으로 나왔을 가능성이 가장 높다. 기기 로그로 확정은 못 함.
- 고침: 글자를 못 읽었는데 인식 대상의 70% 이상이 검정이면 보안 화면 안내(`FrameStats`). 영역 모드에서 글자가 없으면 '영역을 옮기거나 키우세요' 안내(`NoTextInRegion`).
- 진단 로그(태그 `TranslatorService`, `ScreenCapturer`, `ScreenTextRecognizer`): 프레임 크기 · 나이 · 밝기 · 검정 비율, 인식 대상 크기 · 영역, 인식기별 글자 수 · 신뢰도 · 남은 글자, 블록 수, 언어 판별 결과.
- 확인: flutter analyze 0 · flutter test 통과 · Kotlin 단위 테스트 · 디버그 빌드. 기기 확인은 사용자 몫.

## 2026-10-01 · 글자 크기 일관화 · 인식 누락 개선 (이슈 #21, 브랜치 `feat/21-font-recall`, NA-09 · NA-10 · NA-22)
- (PR #20이 develop에 아직 없어 그 브랜치에서 땄다.) 설계는 D-031.
- 글자 크기: `OverlayFontPlan`(줄 높이 기반 공통 기준 · 0.85~1.25배 · 11~20sp), 못 맞추면 막을 늘림. `TranslatedItem.lineHeight` 추가.
- 누락: 인식 1600px · 긴 줄 신뢰도 0.3 · 글자 적은 화면은 색 반전 재시도 · 짧은 글자 언어 판별 보정(Language ID 0.2 → 글자 체계 짐작).
- 확인: flutter analyze 0 · flutter test 통과 · Kotlin 단위 테스트 · 디버그 빌드 통과. 기기 확인은 사용자 몫.
- 남은 일: 기기에서 글자 크기 · 누락 개선 체감, 시간 로그(`ScreenTextRecognizer`)로 속도 영향 확인.

## 2026-10-01 · 번역 속도 · 정확도 개선 (이슈 #19, 브랜치 `feat/19-speed-accuracy`, NA-09 · NA-10 · NA-11)
- (이슈 #17 브랜치를 base로 포함: 아직 develop에 없었음.) 설계는 D-030.
- 속도: ① 자동 모드에서 인식기 3개를 항상 돌리던 것을 **직전에 잘 읽은 인식기 1개**로 먼저 읽고, 결과가 미덥지 않을 때(글자 12자 미만 · 평균 신뢰도 0.8 미만)만 나머지 둘을 병렬로 추가. ② 직전과 같은 화면(이미지 해시 동일)이면 인식 결과 재사용. ③ 같은 글자 · 언어 쌍 번역 결과 LRU 캐시(128개). ④ 쪼개진 블록을 문단으로 묶어 번역 호출 수 감소.
- 정확도: ① 인접 OCR 블록 문단 묶기(`OcrBlockMerger`: 간격 ≤0.6줄 · 글자 크기 ±25% · 왼쪽 정렬 · 가로 겹침 · 앞 블록이 문장부호로 안 끝날 때만). ② 글자 없는 줄(기호 · 숫자뿐) 제거 · 공백 정리(`OcrCleaner`). ③ 줄 끝 하이픈 낱말 이어 붙임. ④ 언어 감지: 한글 · 가나가 글자의 30% 이상이면 Language ID 결과보다 우선(ko · ja) — 한자 많은 일본어가 zh로 읽히는 문제 보정. 감지에 줄바꿈 없는 한 문단 글자를 사용.
- 확인: flutter analyze 0 · flutter test 통과 · Kotlin 단위 테스트(OcrCleanAndMergeTest · ScriptLanguageTest · 하이픈 테스트 추가) 통과 · debug APK 빌드. **전 · 후 시간은 사용자 기기에서 측정** (logcat 태그 `TranslatorService` "번역 시간 … total=…ms"). 이전(#11) 기준 에뮬레이터 약 7~9초, 대부분 OCR.
- 남은 일: 기기에서 시간 · 묶기 오탐(별개 UI 항목이 합쳐지는지) 확인. 필요하면 상수(`MAX_GAP_RATIO` 등) 조정.

## 2026-10-01 · 빠른 언어 편집 · 원문 위에 덮기 (이슈 #17, 브랜치 `feat/17-quick-language-overlay-result`, FL-04 · NA-22)
- (이슈 #16 버블 메뉴 · 문단형 표시 커밋을 base로 포함: 아직 develop에 없었음.) 설계는 D-029.
- 빠른 언어: 설정 탭에 "빠른 언어" 항목 → 편집 화면(`/quick-languages`)에서 언어 목록을 눌러 켜고 끔(최소 1 · 최대 8개). 버블 옵션 메뉴는 여기서 고른 언어만 보여 준다. Pigeon `AppSettings.quickLanguages` · `setQuickLanguages` 추가(기존 네이티브 전용 → Flutter와 공유), Flutter는 엔티티 · 매퍼 · 리포지토리 · `ChangeQuickLanguages` · `QuickLanguagesViewModel` · `QuickLanguagesScreen`, `LanguageList`에 다중 선택(`selectedCodes`).
- 원문 위에 덮기(NA-22): 인식한 글자 영역마다 반투명 검은 막(78%) + 그 위 원문 자리에 흰 번역문(막에 맞춰 22~8sp 자동 조절). 화면을 누르면 닫힘. `TranslatedItem.bounds`(화면 대비 비율, 영역 캡처 오프셋 반영) · `overlay/OverlayResult.kt`. 자리를 아는 번역 항목이 없으면 목록 시트로 대체.
- 확인: flutter analyze 0 · flutter test 통과(QuickLanguagesViewModel 5개) · Kotlin 단위 테스트(OverlayResultTest 3개 포함) 통과 · debug APK 빌드. 기기 확인은 사용자가 직접(에뮬레이터 확인 생략).
- 남은 일: 기기에서 막 위치 · 글자 크기 · 빠른 언어 편집 반영 확인. 설정 화면의 나머지 항목(엔진 · 캡처 모드 · 표시 방식 등)은 아직 UI만 있고 저장 연결 전(FL-06~08).

## 2026-10-01 · 버블 메뉴 · 문단형 표시 (이슈 #16, 브랜치 `feat/16-bubble-menu`, NA-18)
- 길게 누르면 버튼 주위에 카테고리 버블 3개(캡처 범위 · 결과 표시 · 빠른 언어)가 뜨고, 버블을 누르면 그 옵션 메뉴가 열린다. 기존 모드 메뉴는 "캡처 범위" 버블의 옵션 메뉴가 됐다. 설계는 D-028.
- 결과 표시에 **문단**(`paragraph`) 추가: 번역문을 블록 · 문장 구분 없이 한 문단으로 보여 줌. Pigeon `DisplayMode`에 추가 → Flutter 엔티티 · 매퍼 · 라벨 · ARB(ko/en)도 반영.
- 빠른 언어: `Settings.quickLanguages`(기본 ko · en · ja · zh, DataStore, 네이티브 전용). 고르면 대상 언어가 바뀐다. 편집 화면은 FL-04에서.
- 변경: `overlay/FloatingButton.kt`(OptionMenu · BubbleRing), `OverlayController`, `OverlayGeometry.bubbleAngles`, `ResultSheet`(문단 카드 · `paragraphText`), 아이콘 글꼴에 view_list · notes · flip_to_front 추가(D-025 방식으로 재생성), 문자열 ko/en. Pigeon 재생성.
- Notion 명세 갱신: 플로팅 버튼 · 모드 메뉴(O-02), 캡처 범위 · 인식, 오버레이 UI, 개발 기능(사용자 흐름).
- 확인: flutter analyze 0 · flutter test 통과 · Kotlin 단위 테스트(BubbleAndParagraphTest 6개 포함) 통과 · debug APK 빌드. **기기 확인 못 함**: 에뮬레이터가 켜지지 않거나(AVD 정의 파일 누락) 켜져도 화면이 검고 MainActivity가 실행되지 않음.
- 남은 일: 기기에서 버블 위치(화면 위 · 아래 끝, 왼쪽 가장자리) · 옵션 메뉴 · 문단 표시 확인, "원문 위에 덮기"는 NA-22 전까지 목록으로 보임.

## 2026-10-01 · 캡처 범위 모드 (이슈 #12, 브랜치 `feat/12-capture-range-modes`)
- (이슈 #14) 사용자 요청으로 메뉴의 "고정 영역 편집"을 "고정 영역"에 합침: 고정 영역을 고르면 바로 편집 화면이 열리고, 저장 후 버튼 탭 = 번역.
- NA-20 · NA-21 · NA-08 · NA-07 · NA-06(네이티브): 모드 메뉴의 드래그로 지정 · 고정 영역 · 고정 영역 편집을 연결 ("준비 중" 제거). 설계는 D-027.
- 변경: `Settings.fixedRegion` + DataStore 키(`data/settings/NormalizedRegion.kt`), `TranslationPipeline.run(region)` 자르기, `overlay/RegionPicker.kt`(선택 · 편집 화면), `OverlayController` 모드별 탭 동작, 문자열 ko/en 추가.
- 확인: 단위 테스트(NormalizedRegionTest) 통과, Pixel_9 에뮬레이터에서 영역 편집 → 저장 → 탭 시 그 영역 글자 3개만 번역, 드래그 모드에서 영역 선택 창 · 번역 진행 확인.
- 남은 일: 고정 영역 시각 표시(FL-08), 결과 덮어쓰기(NA-22).

## 2026-10-01 · NA-09 번역 속도 개선 (이슈 #11, 브랜치 `feat/11-translation-speed`)
- 단계별 시간 로그 추가: `PipelineTimings`(캡처 · OCR · 언어 감지 · 번역), 태그 `TranslatorService`의 "번역 시간".
- 측정(Pixel_9 (2) 에뮬레이터, 글자 17~21블록 화면): 캡처 0.2~0.3초, 언어 감지 0.1초 이하, 번역 0.3초(첫 회 1.9초), **OCR 17.8초(처음 63초)** → 병목은 문자 인식.
- 조치: 인식 전 이미지를 긴 변 1280px로 줄이고 좌표는 원래 크기로 되돌림(`ScreenTextRecognizer`), 서비스 시작 때 인식기 예열(`warmUp`).
- 결과: 같은 종류 화면 OCR 6.4~7초(약 2.8배 빠름), 전체 약 18초 → 7~9초. 에뮬레이터는 실기기보다 느려 실기기에서는 더 짧을 것.
- 남은 일: 실기기에서 재측정. 더 줄이려면 자동 모드 인식기 3개(한 · 일 · 중)를 줄이는 방법(D-020) — 혼합 화면 정확도와 맞바꿈이라 실기기 결과를 보고 결정.

## 2026-10-01 · NA-18 플로팅 버튼 · 모드 메뉴 · NA-19 결과 목록 시트 (브랜치 `feature/NA-18-floating-button`)
- `overlay/`(Compose, D-024): `OverlayController`(창 4개 관리 · 제스처 · 번역 실행), `FloatingButton`(버튼 · 진행 링 · 닫기 영역 · 모드 메뉴), `ResultSheet`(결과 목록 · 안내), `OverlayComponents`(자체 컴포넌트), `OverlayTheme`(색 토큰 · 아이콘 글꼴), `OverlayWindow`(창 + Lifecycle 주인 + 제스처), `OverlayGeometry`(가장자리 붙기 · 닫기 영역 · 메뉴 위치 · 회전, 순수 로직).
- `translate/TranslationPipeline`: 캡처 → OCR → 언어 감지 → `MlKitTranslationEngine`(NA-12, develop에 먼저 merge된 것) → 결과 조립(`TranslationAssembler`, 순수 로직).
- `ScreenCapturer.awaitFreshFrame()`: 버튼을 숨긴 뒤의 프레임을 기다림. `TranslatorService`: 세션 시작 때 오버레이 띄움 · 종료 때 정리, 회전 전달, 엔진 수명 관리.
- Gradle: Compose 컴파일러 플러그인(Kotlin 2.4.0), `buildFeatures.compose`, compose-bom 2026.09.00(ui · foundation), 테스트용 kotlinx-coroutines-test. 리소스: `res/font/material_symbols_rounded.ttf`(3.4KB 부분 글꼴, D-025), `values-night/colors.xml`, 색 토큰 추가, 오버레이 문구 ko/en.
- 테스트: Kotlin `OverlayGeometryTest` 7 · `TranslationAssemblerTest` 6 · `TranslationPipelineTest` 2 추가 (testDebugUnitTest 37개 전부 통과). flutter analyze 0, flutter test 통과, debug APK 빌드. Flutter 코드 변경 없음.
- 기기 확인 못 함: 에뮬레이터(Pixel_9)를 다른 스레드가 쓰는 중이라 실행하지 않음 → 기기에서 볼 것: 버튼 끌기 · 가장자리 붙기 · 닫기 영역 종료, 길게 눌러 메뉴, 탭 → 결과 시트(캡처에 버튼이 안 찍히는지), 복사, 회전, 다크 모드, 첫 사용 때 언어 모델 내려받기 시간.
- 남은 일: 기기 확인 · 조정, 캡처 모드(2단계), AI로 다시 번역(NA-13), 버튼 크기 · 투명도(FL-07).

## 2026-10-01 · NA-11 번역 엔진 인터페이스 · NA-12 ML Kit 번역 엔진 (브랜치 `feature/NA-11-translation-engine`)
- `translate/TranslationEngine`(NA-11): 엔진 규약(`supports` · `translate` · `isLanguageAvailable` · `downloadLanguage` · `deleteLanguage` · `close`), 요청 · 결과, 오류 종류(`TranslationError`), 예외 대신 `EngineResult`. Gemini 등은 이 인터페이스를 구현해 끼운다.
- `translate/MlKitTranslationEngine`(NA-12): 원문 auto면 Language ID로 감지, 영어 중간 언어 때문에 영어 아닌 쌍은 영어 모델도 필요, 모델이 없으면 (자동 내려받기 켜짐) Wi-Fi 조건 옵션으로 내려받고 번역 / 꺼짐이면 `ModelNotDownloaded`. 같은 언어 · 빈 글자는 그대로 돌려줌.
- `translate/OnDeviceBackend`: ML Kit 호출만 감싼 층(번역기 캐시, RemoteModelManager) + `TranslationErrorMapper`(네트워크 · 저장 공간 · 기타). 규칙을 ML Kit 없이 테스트하려고 분리.
- Gradle은 이미 `translate:17.0.3` 있어 변경 없음. `LanguageDetector`의 `await` 확장을 internal로 열어 재사용.
- Kotlin 단위 테스트 `MlKitTranslationEngineTest` 9개 통과 (testDebugUnitTest 전체 성공). 기기 · APK 확인 안 함 (에뮬레이터 사용 금지 지시).
- 남은 일: 번역 Pigeon 브릿지는 아직 없어 네이티브에만 둠. 서비스(NA-18 이후)에서 엔진 호출 · 캡처 → OCR → 감지 → 번역 연결, 오버레이 표시, ML Kit 대체 로직(NA-13/14 때).

## 2026-09-30 · NA-10 언어 감지 (브랜치 `feature/NA-10-language-detection`, NA-09 위에 쌓음)
- `translate/LanguageDetector`: 블록별 ML Kit Language ID(신뢰도 0.5 미만 = 모름), 대상 언어는 저장된 설정.
- `translate/LanguagePlan`(순수 로직): 언어 코드 정리(지역 · 문자 표기 제거, 옛 코드 변환, 로마자 표기 비라틴 = 모름), 블록별 결정 — 번역 / 대상과 같아 건너뜀 / 엔진 미지원 / 모름. Language ID가 모르면 OCR 추정 언어를 씀 (D-021).
- 서비스 `detectLanguages()`, 디버그 "캡처 테스트"에 결정별 개수 로그. Kotlin 단위 테스트 `LanguagePlanTest` 7개 통과, debug APK 빌드 · analyze · flutter test 통과.
- 기기 확인은 에뮬레이터 대기 (첫 Pixel_9가 디스크 부족으로 안 켜짐).

## 2026-09-30 · NA-09 문자 인식 (브랜치 `feature/NA-09-text-recognition`, NA-05 위에 쌓음)
- `ocr/`: `ScreenTextRecognizer`(ML Kit v2, 인식기는 처음 쓸 때 만들고 서비스 종료 때 닫음), `OcrSelection`(인식기 고르기 · 낮은 신뢰도 거르기 · 결과 고르기, 순수 로직), 블록 · 줄 · 좌표 · 추정 언어 모델.
- 서비스 `recognizeText()`, 디버그 "캡처 테스트"에 인식 결과 · 소요 시간 로그.
- Gradle: `text-recognition-devanagari`, `testImplementation junit` 추가. Kotlin 단위 테스트 `OcrSelectionTest` 6개 통과.
- 기기 확인 못 함: Pixel_5는 종료되어 있고 Pixel_9는 다른 앱(music_download_play_app)이 사용 중.
- 사용자 확인 필요: 자동 모드 인식기 고르기 (D-020).

## 2026-09-30 · NA-05 프레임 캡처 · NA-04 세션 관리 (브랜치 `feature/NA-05-frame-capture`)
- `capture/ScreenCapturer`: VirtualDisplay + ImageReader, 최신 프레임 유지, RGBA → Bitmap(rowStride 패딩 제거), 검은 화면 감지, 회전 대응 (D-019).
- `TranslatorService`: 세션 시작 때 캡처 준비 · 종료 때 해제, `captureFrame()`(NA-18이 부를 곳), 캡처 대상 크기 변경 콜백, 디버그 전용 알림 "캡처 테스트".
- 앱 이름을 문자열 리소스로 (영어 기기에서 "Screen Translate").
- 확인 (Pixel_5 에뮬레이터, API 33 — Pixel_9는 다른 쪽이 조작 중이라 전용 에뮬레이터를 따로 띄움):
  - 세로 1080×2340 ✅, 가로 2340×1080 ✅, 다시 세로 ✅ (첫 구현은 13에서 회전 뒤 화면이 어긋나 수정), 검은 화면 → Blank ✅, 멈춘 화면 반복 캡처 ✅.
  - Android 14+ 회전 경로(onCapturedContentResize)는 기기 확인 전.
- analyze 0, 테스트 16개 통과, debug APK 빌드.

## 2026-09-29 · 클린 아키텍처 적용 (D-018, 브랜치 `refactor/clean-architecture`)
- 기능별 domain(entities · repositories · usecases) / data(datasources · mappers · repositories) / presentation(screens · view_models · widgets) + `di.dart`.
- service · settings · permission: 유스케이스 추가(서비스 4, 설정 7, 권한 3), 데이터소스로 Pigeon · 플러그인 감쌈, 도메인 자체 열거형(ServiceStatus, EngineType 등) + 매퍼.
- ViewModel은 유스케이스만 호출. 화면 파일은 screens/ 등으로 이동.
- `test/architecture_test.dart` 추가 → 도메인이 Flutter를 쓰던 곳(SupportedLanguage.displayName) 발견 · 수정.
- 테스트 16개 통과, analyze 0, debug APK 빌드 성공. 동작 변경 없음.

## 2026-09-29 · FL-02 권한 확인 · 요청 (브랜치 `feature/FL-02-permissions`, NA-02 위에 쌓음)
- 사용자 제보: 권한 화면에서 알림 팝업이 안 뜸 → 퍼블리싱용 가짜 동작이었음. 실제로 연결.
- `permission_handler`로 확인 · 요청: 알림은 시스템 팝업(두 번 거부해 막히면 앱 설정), 다른 앱 위 표시는 시스템 설정 화면. 앱으로 돌아오면 다시 확인(AppLifecycleListener).
- `PermissionViewModel`(keepAlive)을 권한 화면 · 홈이 같이 본다. 홈 시작 버튼은 권한이 빠지면 비활성 + "권한을 허용해야 시작할 수 있어요" → 권한 화면.
- 테스트: PermissionViewModel 4개, 첫 실행 흐름 위젯 테스트를 가짜 권한으로. 전체 14개 통과, analyze 0, debug APK 빌드.
- 기기 확인(Pixel_9, emulator-5554): 알림 "허용하기" → 시스템 팝업 → 허용됨 ✅ / "설정 열기" → 다른 앱 위 표시 설정(Android 11+는 앱 목록이 뜸) → 켜고 돌아오면 허용됨 ✅ / 둘 다 허용 → 홈 시작 버튼 활성 ✅.
- 버그 수정: 동의 창을 둔 채 다른 앱으로 가면 결과가 안 와서 "동의 대기"에 멈추고 시작 버튼이 막혔음 → 동의 화면 singleInstance, 대기 중에 다시 누르면("동의 창 다시 열기") 동의 화면을 다시 띄움, 결과 없이 사라지면 꺼짐으로 되돌림.
  - 수정 후 기기 재현은 끝까지 못 함: 같은 에뮬레이터를 다른 쪽에서 동시에 조작하고 있어(런처로 바뀜 등) 결과를 믿을 수 없어 중단. 로직은 단위 테스트로 확인.

## 2026-09-29 · NA-02 포그라운드 서비스 · NA-03 서비스 알림 · FL-03 시작/중지 (브랜치 `feature/NA-02-foreground-service`)
- PR #1(1단계 UI) develop에 merge (사용자 승인).
- 네이티브: `TranslatorService`(mediaProjection 포그라운드 서비스), `CaptureConsentActivity`(동의 창, 전체 화면 기본), `ServiceNotification`(채널 · 중지 동작 · 앱 열기), Manifest 등록, 알림 문구 ko/en · 색 리소스. 상태 ERROR 추가 (D-017).
- Pigeon: `ServiceHostApi.startService()` · `stopService()`, `ServiceState.error`.
- Flutter: `ServiceRepository.start/stop`, `ServiceViewModel`(상태 스트림 + toggle), 홈 시작 버튼 · 상태 카드를 실제 상태에 연결(꺼짐 · 동의 대기 · 실행 중 · 오류). 테스트용 `test/fakes.dart`.
- 테스트: ServiceViewModel 6개(mocktail), 전체 통과. analyze 0, debug APK 빌드 성공.
- 에뮬레이터(API 37) 확인: 시작 → 동의 창(전체 화면 기본) → 포그라운드 서비스(type mediaProjection) + 알림 → 홈 "실행 중" 반영 ✅.
  - 추가 확인(사용자 허락 후): 동의 취소 → 꺼짐 · 서비스 없음 ✅ / 앱 "번역 중지" → 서비스 종료 · 꺼짐 ✅ / 알림 "중지" → 서비스 종료, 앱 복귀 시 꺼짐 ✅.
  - 참고: 첫 시험 때 "취소"를 누르려던 탭이 "화면 공유"에 눌려 동의가 한 번 허용됨 → 곧바로 앱을 강제 종료해 세션 종료.
  - **발견**: 알림 권한(POST_NOTIFICATIONS)이 없으면 Android 13+에서 서비스 알림이 보이지 않아 "중지"를 쓸 수 없다. 지금 권한 화면은 자리 표시라 실제로 권한을 요청하지 않음 → FL-02를 실제 권한 요청으로 먼저 연결해야 한다. (시험 때만 adb로 부여 후 원래대로 회수)
- 남은 일: FL-02 실제 권한 확인 · 요청 → NA-04 나머지(세션 관리) · NA-05 프레임 캡처.

## 2026-09-29 · UI 피드백 1차 반영 (D-015, D-016)
- 앱 자체 컴포넌트 `lib/core/ui/` (Pressable, AppPage/AppHeader, AppBottomNav, AppButton, AppIconButton, AppCard/AppSection, AppListTile, AppSwitch, AppSegmented/AppChip, AppSlider/AppProgressBar, AppSearchField, AppBadge/AppStatusPill). 화면에서 Material 버튼 · AppBar · ListTile · Switch · Chip · Slider 제거.
- 테마: 물결 효과 끔, 그림자 primary 물듦, primary 버튼 빛.
- 하단 탭 홈 · 언어 · 설정 (`StatefulShellRoute`, `app_shell.dart`), 대상 언어 · 앱 정보는 덮어 열기. `createRouter(initialLocation)` 추가.
- 홈: 캡처 모드 타일 제거 → 대상 언어 · 언어 모델 타일 + 엔진 줄, 상태 알약(꺼짐/실행 중), "자동 감지 → 대상 언어".
- 언어 탭 = 대상 언어 + 언어 모델, 설정 탭 = 엔진 · 캡처 기본값 · 표시 · 앱 정보.
- 지원하지 않는 기기 언어는 한국어로 표시. 상태 알약 긴 문구 넘침 수정.
- analyze 0, test 통과, debug APK 빌드 성공. 에뮬레이터 실기 확인은 연결이 끊겨 못 함 → 테스트 스크린샷으로 확인.

## 2026-09-29 · 1단계 UI 퍼블리싱 (브랜치 `ui/stage1-screens`)
- Git 규칙 · 템플릿 정의 ([git.md](git.md)), GitHub에 main · develop 생성, 기본 브랜치 develop.
- 화면(자리 표시 데이터, 화면 안에서만 상태 변경):
  - FL-01 온보딩: 소개 3장 + 대상 언어 선택, 건너뛰기, 페이지 점, "시작하기 →" 흰 알약
  - FL-02 권한 안내: 다른 앱 위 표시 · 알림 카드, 허용 상태, 둘 다 허용해야 계속하기
  - FL-03 홈: 알림 · 설정 버튼, 상태 카드, 시작/중지 토글, 캡처 모드 선택, 최근 기록 빈 상태
  - FL-04 언어 목록(검색, 원문 인식 불가 표시) · 설정용 언어 선택 화면
  - FL-06 설정: 대상 언어, 언어 모델, 엔진(AI는 비활성 + 이유), 캡처 모드, 고정 영역 초기화, 표시 방식, 버튼 크기 · 투명도, 앱 정보
  - FL-05 언어 모델: Wi-Fi 전용, 받은/받을 수 있는 언어, 진행률(가짜), 대상 전용 배지
  - FL-14 정보: 버전, 개인정보처리방침(주소 미정 → 비활성), 오픈소스 라이선스
- 공통 위젯: IconBadge, CircleIconButton, WhitePillButton, SectionTitle, 열거형 문구 `core/l10n/labels.dart`.
- 테마 보정: 컴포넌트 글자 스타일을 textTheme에서 파생.
- 스크린샷 테스트 `test/screenshots/` (기본 건너뜀): `flutter test --run-skipped -t screenshot test/screenshots` → `build/screenshots/`.
- 남은 일: 사용자 검증 · 피드백 반영 → develop merge(승인 후) → 기능 연결(NA-02~). 오버레이(NA-18 · NA-19)는 네이티브 화면이라 해당 기능 때 만든다.

## 2026-09-29 · NA-01 Pigeon 브리지 · NA-16 설정 저장소
- Pigeon 정의 `pigeons/translator_api.dart` → `lib/core/bridge/translator_api.g.dart`, `android/.../bridge/TranslatorApi.g.kt`.
  - `SettingsHostApi`(설정 조회 · 변경, 네이티브는 suspend), `ServiceHostApi`(서비스 상태 조회), `TranslatorEventApi`(이벤트: 서비스 상태 · 설정 변경).
- 네이티브: `data/settings/`(Settings 모델, DataStore `SettingsRepository`), `service/TranslatorServiceState`(StateFlow, NA-02에서 갱신), `bridge/`(HostApi 구현, 이벤트 핸들러, Pigeon ↔ 네이티브 변환), `AppGraph`(서비스와 공유할 싱글턴), `MainActivity`에서 등록 · 해제.
- Flutter: `core/bridge/bridge_providers.dart`(API · 이벤트 버스 provider), `features/settings`(TranslatorSettings freezed, SettingsRepository), `features/service`(ServiceRepository).
- 테스트: `test/features/settings/pigeon_settings_repository_test.dart` (mocktail). analyze 0, test 통과, debug APK 빌드 성공.
- 기기 실행 확인은 아직 (화면에서 쓰는 곳이 FL-01/FL-03부터).
- 남은 일: NA-02 포그라운드 서비스 · NA-03 서비스 알림.

## 2026-09-29 · 디자인 적용 (D-008)
- [design.md](design.md)를 확정 팔레트 · 모양 · 화면 구성으로 다시 씀.
- 테마: `app_colors.dart` 교체, `app_tokens.dart`(ThemeExtension: 배경 · accent · 그라데이션 · 그림자 · 치수) 추가, `app_theme.dart` 알약 버튼 · 칩 · 시트 28dp.
- 공통 위젯: `lib/core/widgets/app_card.dart`(24dp + 그림자), `accent_title.dart`(한 단어 강조 제목).
- 홈 레이아웃: 인사 + 알림 버튼 → 그라데이션 상태 카드 → 시작 버튼(상태 점) → 캡처 모드 타일 3개 → 최근 기록(칩 필터, 빈 상태). 값은 자리 표시, 동작은 FL-03 이후 연결.
- ARB(ko/en) 문자열 추가. pubspec에 `material_symbols_icons` 추가 (D-009).
- `flutter analyze` 이상 없음, `flutter test` 통과.
- 빌드 해결: app Gradle `compileSdk { version = release(37) { minorApiLevel = 0 } }` (설치된 플랫폼 이름이 `android-37.0`). `flutter build apk --debug` 성공.
- git 저장소 생성 (커밋 없음).
- 남은 일: NA-01 Pigeon 브리지.

## 2026-09-29 · 0단계 기반 세팅
- 디자인 방향 확정: 화이트 + 연한 초록 포인트, 미니멀 · 모노톤 → [design.md](design.md), `lib/app/theme/`.
- pubspec 의존성 추가 (riverpod 3 + generator, go_router, freezed, json_serializable, pigeon, permission_handler, url_launcher, intl, l10n, mocktail).
- 카운터 예제 삭제 → `lib/app` (App, 라우터, 테마), `lib/features/home` (홈 자리 표시), `lib/l10n` (ko/en ARB, 임시 앱 이름 "화면 번역").
- AndroidManifest 권한 추가, 앱 라벨 "화면 번역". app Gradle에 lifecycle-service, coroutines, DataStore, ML Kit(OCR 4종, language-id, translate) 추가. Compose는 NA-18에서 추가.
- `flutter analyze` 이상 없음, `flutter test` 통과.
- 막힌 것: `flutter build apk --debug` 실패. permission_handler_android 14.1.0이 compileSdk 37을 요구하는데 SDK에 `android-37.0`만 있고 `android-37`을 못 찾음 → SDK Platform 37 설치 필요.
- 남은 일: 빌드 확인 → NA-01 Pigeon 브리지.

## 2026-09-29 · 문서 · 규칙 세팅
- 현재 상태 확인: `flutter create` 직후 기본 카운터 앱 (패키지 `translation_poc_app`, applicationId `com.example.translation_poc_app`, Flutter 3.47.3 / Dart 3.13.3). git 저장소 아님, 추가 의존성 없음, iOS 폴더 있음(범위 밖).
- `CLAUDE.md`, `docs/` (README, architecture, roadmap, progress, decisions) 작성.
- Notion 세부 기능 DB에서 1단계(19개) 목록을 [roadmap.md](roadmap.md)에 순서대로 정리.
- 남은 일: 0단계 기반 세팅 (applicationId 확정 필요) → NA-01 Pigeon 브리지부터.

## AI 번역 엔진 (NA-13, #94)
- Gemini REST 엔진 + ML Kit 대체 엔진 추가. 키 제공자는 비어 있어(키 저장 방식 결정 대기) 동작은 아직 ML Kit과 같다. 새 의존성은 테스트용 org.json뿐. 단위 테스트 6개 추가.

## Gemini API 키 등록 BYOK (NA-13, #96)
- 설정에서 본인 Gemini 키 입력 → Keystore 암호화 저장, 키 값은 Flutter로 내보내지 않음(저장 여부만). 키가 있어야 Gemini 선택 가능, 키 삭제 시 ML Kit 복귀. Pigeon: hasApiKey/setApiKey/clearApiKey. 새 UI 컴포넌트 AppTextField. 기기 실측 전.

## API 키 보기/수정 + 등록됨 오표시 수정 (NA-13, #98)
- 원인: 키 존재를 저장 항목 유무로만 판단해, 백업 복원된(못 읽는) 암호문도 등록됨으로 보임. 이제 복호화 성공해야 등록됨, 키 저장소를 백업에서 제외. 등록된 키는 가려서 채우고 보기 토글 · 수정 · 삭제. Pigeon hasApiKey → getApiKey(String?).

## AI 실패 시 ML Kit 대체 안내 (NA-13, #102)
- Gemini가 실패해 ML Kit으로 대체되면 이유(키 없음 · 키 거부 · 한도/서버 · 오프라인)를 토스트로 알린다. 20초에 한 번. 오류 종류 NoApiKey/InvalidApiKey/ServiceBusy 추가.

## Gemini 오류 구분 (NA-13, #104)
- 4xx를 전부 키 거부로 표시하던 것을 응답 본문으로 구분: API_KEY_INVALID만 키 거부, 403은 접근 거부(계정 · 지역 · 연령), 그 외는 일반 실패(로그에 응답 일부). 키 저장 때 모든 공백 제거. 엔드포인트 · 모델 · 헤더는 잘못된 키로 호출해 400 API_KEY_INVALID를 확인.

## API 키 테스트 · 발급 링크 (NA-13, #106)
- AI 번역 설정에 "키 테스트"(실제 짧은 호출, 구글이 준 거부 이유를 화면에 표시)와 AI Studio 키 발급 링크 추가. Pigeon testApiKey. 새 의존성 없음(url_launcher는 이미 있었음).

## Gemini 404 수정 (NA-13, #108)
- 원인: 공식 모델 목록상 Gemini 2.5는 새 프로젝트에서 접근 불가라 404. 모델을 gemini-3.5-flash-lite로, 404면 gemini-3.1-flash-lite로 재시도. 모델 이름은 자주 바뀌므로 MODELS 한 곳에서 관리.

## 번역 기록 "전체 삭제" 잘림 수정 (FL-13, #111)
- 원인: AppHeader 양옆 칸이 56px 고정이라 글자 버튼("전체 삭제")이 말줄임으로 잘렸다. 양옆 동작을 내용 너비로 자라게 하고 제목은 가운데를 유지하도록 Stack으로 바꿨다. 헤더 위젯 테스트 추가. 기기 확인 전.

## AI 번역 설정: 연령 확인 · 말투 · 용어집 (FL-09 · FL-11, #118)
- Notion 명세 확인 후 구현(설계 D-049). Pigeon: `AiTone`, `GlossaryEntry`, `AppSettings.ageConfirmed/aiTone/glossary`, `setAgeConfirmed/setAiTone/setGlossary`. 네이티브: DataStore 키 3개, 연령 확인 전 Gemini 차단(설정 읽기 · setEngine · 서비스), 프롬프트에 말투 · 용어집, 캐시 키에 옵션. Flutter: `AiOptionsViewModel` · 유스케이스 3개 · AI 번역 설정 화면(연령 스위치 → 전송 고지 → 키 → 말투 · 용어집), 엔진 목록에 "만 18세 확인 필요" 안내. 문구(ko/en) · 플로팅 버튼 엔진 메뉴 문구 갱신.
- 확인: `flutter analyze` 0, `flutter test` 통과(ViewModel · 저장소 매퍼 · 엔진 선택 규칙), 네이티브 단위 테스트(용어집 정리 · 저장 형식 · 프롬프트 · 캐시 키) 통과, `flutter build apk --debug` 성공. 화면 스크린샷 2장(11 · 12) 추가. 기기 확인 전.
- 새 의존성 없음.

## 단어장 저장소 · 화면 (AD-03 저장소 · AD-04 · AD-05 · AD-06, #120)
- Notion 명세 확인 후 구현(설계 D-050). 네이티브: Room 표 `wordbooks` · `vocabulary_words`(DB v2, 자동 마이그레이션), `VocabularyRepository`(저장 · 이동 합치기 · 이름 규칙), Pigeon `VocabularyHostApi`(`Wordbook` · `VocabWord` · `VocabSort`). Flutter: `features/vocabulary` — 단어장 목록 · 관리(X-03), 단어장 상세(X-04: 검색 · 정렬 · 이동 · 삭제 · 외운 체크), 단어 상세(X-05), 홈에 "단어장" 진입 줄.
- 확인: `flutter analyze` 0, `flutter test` 통과(ViewModel 18개 · 화면 6개), 네이티브 단위 테스트(이름 · 저장 내용 정리) 통과, `flutter build apk --debug` 성공. 화면 스크린샷 3장(13~15) 추가. 기기 확인 전.
- 새 의존성 없음. 남은 일: AD-01 단어 선택 · AD-02 사전 카드 · AD-03 저장 UI(오버레이).

## 단어 선택 · 사전 카드 · 단어 저장 (AD-01 · AD-02 · AD-03, #122)
- Notion 명세 확인 후 구현(설계 D-051). 네이티브: `WordSelection`(탭한 자리 → 단어), `WordLookup`(ML Kit 번역 + AI 풀이 동시 조회), `GeminiDictionary`(JSON 풀이), 오버레이 `WordCardSheet`(X-01 사전 카드 · X-02 단어장 선택 · 저장 완료). 결과 시트 원문 탭, 덮어쓰기 막 길게 누르기, 드래그 영역 "단어 선택" 토글로 단어를 고른다. 저장은 `VocabularyRepository.saveWord`(#120).
- 확인: `flutter analyze` 0, `flutter test` 통과, 네이티브 단위 테스트(단어 경계 8 · 조회 7 · AI 풀이 7) 통과, `flutter build apk --debug` 성공. 기기 확인 전 — 확인 항목: 시트 원문 단어 탭 → 카드 → 저장 → 앱 단어장에 나타남 / AI 엔진일 때 뜻 · 발음 · 문맥 뜻 / 새 단어장 이름 입력 시 키보드가 시트를 가리지 않는지 / 덮어쓰기 길게 누르기 / 드래그 단어 선택.
- 남은 일: 출처 앱(사용 정보 접근 권한 결정 필요), 학습(AD-07~14).

## API 키 접근 PIN 잠금 (NA-13 보강, #124)
- 설계 D-052. Pigeon: `isApiKeyPinEnabled` · `verifyApiKeyPin` · `setApiKeyPin` · `clearApiKeyPin` · `resetApiKeyProtection`. 네이티브: `ApiKeyStore`에 PIN(salt + PBKDF2 해시, Keystore 암호화) 저장 · 검증. Flutter: 유스케이스 5개, `ApiKeyPinViewModel`, PIN 입력 시트 · 분실 초기화 시트, AI 번역 설정에 "키 잠금 PIN" 줄과 잠금 카드. 문구(ko/en) 추가.
- 확인: `flutter analyze` 0, `flutter test`(ViewModel PIN 테스트 6개 추가), `flutter build apk --debug`. 기기 확인 전 — 확인 항목: PIN 켜기(두 번 입력) → 화면 나갔다 들어오면 잠김 → 틀린 PIN 오류 → 맞으면 키 보임 · 수정 · 삭제 → PIN 변경 · 끄기 → "PIN을 잊었어요"로 초기화(키 삭제 · ML Kit 복귀) → PIN 켠 채로도 번역이 정상 동작.
- 새 의존성 없음.

## 단어장 직접 추가 · 편집 시트 · 기록에서 추가 (AD-03, #126 — PR A)
- 설계 D-053. 단어장 상세 "+"와 번역 기록 상세 시트의 "단어장에 추가"가 같은 편집 시트(`WordEditSheet`: 단어 · 뜻 · 발음 · 품사 · 문맥 뜻 · 예문 + 단어장 칩/새 단어장)를 거쳐 저장한다. Pigeon `saveWord`/`VocabWordInput` 추가, 유스케이스 `SaveWord`, `WordEditViewModel`, `AppTextField.maxLines`(design.md 갱신). 문구(ko/en) 추가.
- 확인: `flutter analyze` 0, `flutter test` 통과(편집 시트 · 직접 추가 · 기록 연결 테스트 3개 추가), 네이티브 `flutter build apk --debug`. 기기 확인 전 — 확인 항목: 단어장 상세 "+" → 입력 → 저장 → 목록에 보임 / 새 단어장으로 저장 / 기록 카드 탭 → 글 드래그 선택 → "단어장에 추가" → 칸이 채워져 있음.
- 남은 일(PR B): 오버레이 사전 카드 → 편집 → 단어장 선택, 문단형 결과에서 단어 고르기.

## 오버레이 저장 전 편집 · 문단형에서 단어 고르기 (AD-01 · AD-03, #126 — PR B)
- 설계 D-054. 오버레이: 사전 카드 → 편집 화면(`WordCardState.Editing`, `WordEdit`) → 단어장 선택 → 저장. 결과 시트의 문단형에 "원문에서 단어 고르기" 토글. 문구(ko/en) 추가.
- 확인: `flutter analyze` 0, `flutter test` 통과, 네이티브 단위 테스트(`WordEditTest` 3개 추가) 통과, `flutter build apk --debug`. 기기 확인 전 — 확인 항목: 카드 "단어장에 저장" → 편집 화면에서 단어 · 뜻 고침 → 다음 → 단어장 선택 → 저장한 내용이 앱 단어장에 고친 대로 보임 / 단어장 선택에서 뒤로 → 고친 값 유지 / 편집 칸에서 키보드가 시트를 가리지 않는지 / 표시 방식을 문단형으로 두고 번역 → "원문에서 단어 고르기" → 단어 탭 → 카드.

## 단어장 테스트 · 단어장 고르기 · 결과 카드에서 추가 (AD-03 · AD-07 · AD-09, #129)
- 설계 D-055. (1) 오버레이 결과 목록 카드의 "단어장에 추가" → 원문 · 번역이 채워진 편집 화면(`openBlockAdd`, `WordCardState.Editing`) → 단어장 선택 → 저장. (2) 편집 시트의 단어장 칩 → 고른 단어장 칸 + 목록 시트(`showWordbookPickerSheet` 확장, `WordbookSelector`). (3) 학습 시작(L-01)과 암기 테스트(L-03, 4지선다 · 직접 입력): `CreateWordTest`, `WordTestViewModel`, 화면 2개, 단어장 목록 맨 위 "단어 학습" 카드. `AppTextField`에 `onSubmitted` · `enabled` 추가. 문구(ko/en) 추가.
- 확인: `flutter analyze` 0, `flutter test` 통과(문제 만들기 · 정답 판정 · ViewModel · 선택 시트 · 테스트 흐름), `flutter build apk --debug` 성공. 기기 확인 전 — 확인 항목: 번역 후 결과 카드의 "단어장에 추가" → 단어 · 뜻이 채워져 있음 → 고쳐서 저장 → 앱 단어장에 보임 / 편집 시트의 단어장 칸 → 목록 시트에서 고르기 · 새 단어장 / 단어장 목록 "단어 학습" → 단어장 고르기 → 암기 테스트 두 방식 / 단어 4개 미만이면 4지선다 비활성 안내.
- 새 의존성 없음.

## 카드 학습 (AD-08, #131)
- 설계 D-056. `/learning/cards/:id` 카드 학습(L-02): 카드 탭 → 뒤집혀 뜻(발음 · 품사 · 문맥 뜻), 좌우 스와이프 또는 하단 버튼으로 외움 · 못 외움 기록(외움 표시는 즉시 단어장에 반영), 다 넘기면 결과 요약 + "못 외운 단어만 다시 보기" · "처음부터 다시". 유스케이스 `CreateFlashcardDeck`, `FlashcardsViewModel`. 학습 시작에서 카드 학습이 열림. 문구(ko/en) 추가.
- 확인: `flutter analyze` 0, `flutter test` 통과(ViewModel 1 · 화면 흐름 1 추가), `flutter build apk --debug` 성공. 기기 확인 전 — 확인 항목: 카드 탭 뒤집힘 / 오른쪽 · 왼쪽 스와이프 애니메이션과 "외웠어요" · "못 외웠어요" 표시 / 버튼으로도 넘어감 / 결과에서 못 외운 단어만 다시 / 단어장 상세에 외운 표시 반영.
- 새 의존성 없음.

## 선 잇기 매칭 (AD-11, #133)
- 설계 D-057. `/learning/match/:id` 선 잇기(L-05): 단어 열 · 뜻 열 블록을 드래그로 이어 짝을 맞힌다. 맞으면 블록이 깨지고 아래에서 새 쌍이 채워지며, 5쌍마다 남은 블록을 섞는다. 틀리면 빨간 선이 잠깐 보이고 오답으로 기록된다. 단어를 다 맞히면 점수(처음에 맞힌 수) · 틀린 단어 결과. 학습 시작 화면에 "미니게임" 구역(선 잇기 열림, 하강형 타이핑 · 단어 조립은 준비 중). 도메인 `LineMatchGame`(바뀌지 않는 값, 순서 고정용 `Random` 주입), `CreateLineMatchGame`, `LineMatchViewModel`. 문구(ko/en) 추가.
- 확인: `flutter analyze` 0, `flutter test` 통과(게임 규칙 5 · 드래그 화면 흐름 1 추가), `flutter build apk --debug` 성공. 기기 확인 전 — 확인 항목: 단어 블록을 뜻 블록까지 끌면 선이 따라옴 / 맞으면 초록 선 후 블록이 사라지고 아래에서 새 블록 / 틀리면 빨간 선 / 다 맞히면 결과 / 목록 스크롤과 안 겹침.
- 새 의존성 없음.

## 하강형 타이핑 (AD-12, #135)
- 설계 D-058. `/learning/falling/:id` 하강형 타이핑(L-06): 방식(단어→뜻 / 뜻→철자) 고르기 → 위에서 블록이 떨어지고 하단 입력창에 맞는 글을 치면 즉시 파괴(제출 키 없음, 키보드 유지). 바닥에 닿으면 목숨(3개)이 줄고 0이면 결과(점수 · 없앤 수 · 놓친 단어). 많이 없앨수록 빨라진다. 도메인 `FallingGame`(순수 Dart, `update(초)` · `submit`), `CreateFallingGame`, `FallingViewModel`. 학습 시작에서 열림. 문구(ko/en) 추가.
- 확인: `flutter analyze` 0, `flutter test` 통과(게임 규칙 6 · 화면 흐름 1 추가), `flutter build apk --debug` 성공. 기기 확인 전 — 확인 항목: 블록이 부드럽게 떨어지는지 / 입력하면 바로 사라지는지(한글 입력 조합 포함) / 키보드가 입력창을 가리지 않는지 / 바닥에 닿으면 목숨 감소 · 종료 / 점점 빨라짐 / 다시 하기.
- 새 의존성 없음.

## 단어 조립 (AD-13, #137)
- 설계 D-059. `/learning/assembly/:id` 단어 조립(L-07): 방식(조각 고르기 / 글자 정렬) 선택 → 뜻을 보고 한 문제씩 → 확인하면 정답 · 오답 → 다음 → 점수와 틀린 단어. 조각 고르기는 카드를 탭해 완성 칸에 채우고 탭해서 빼며(되돌리기 버튼도), 다른 단어의 조각이 방해로 섞인다. 글자 정렬은 섞인 글자 카드를 끌어 자리를 바꾼다. 도메인 `AssemblyQuestion`(순수 Dart), `CreateAssemblyGame`, `AssemblyViewModel`. 학습 시작에서 열림(미니게임 3종 모두 열림). 문구(ko/en) 추가.
- 확인: `flutter analyze` 0, `flutter test` 통과(문제 만들기 3 · ViewModel 2 · 화면 흐름 1 추가), `flutter build apk --debug` 성공. 기기 확인 전 — 확인 항목: 조각 탭 → 완성 칸에 쌓임 / 탭해서 빼기 · 되돌리기 / 글자 카드 끌어 순서 바꾸기(가로 스크롤 포함) / 확인 후 정답 · 오답 색 / 결과.
- 새 의존성 없음.

## 오늘의 단어 (AD-14, #139)
- 설계 D-060. 홈(S-03)에 "오늘의 단어" 카드: 날짜로 정한 저장 단어 한 개 + 뜻 보기 4개 문제(오답 보기는 다른 단어 뜻), 답하면 정답 여부와 뜻, "다른 단어"로 다음 단어. 단어가 하나뿐이면 보기 없이 "뜻 보기" 버튼. 저장한 단어가 없으면 카드 숨김. 도메인 `DailyWord` · `GetWordOfTheDay`, `WordOfTheDayViewModel`, `WordOfTheDayCard`. 문구(ko/en) 추가.
- 확인: `flutter analyze` 0, `flutter test` 통과(선택 규칙 2 · 홈 카드 2 추가), `flutter build apk --debug` 성공. 기기 확인 전 — 확인 항목: 단어를 저장한 뒤 홈에 카드 표시 / 보기 선택 → 정답 · 오답 색 / "다른 단어" / 단어 없으면 카드 없음 / 다음 날 다른 단어.
- 새 의존성 없음.

## 알림 · 시스템 메시지 통일 (UI-01, #141)
- 설계 D-061. 공통 컴포넌트 `AppToast` · `AppNotice` · `AppEmptyState` · `showAppConfirm` 추가(`lib/core/ui`), 오류 글자 · 빈 상태 · 확인 시트를 이것으로 교체. API 키 저장 · 삭제와 모델 받기 실패에 토스트. 안드로이드 `OverlayToast`로 AI 대체 안내의 시스템 Toast를 대체. design.md에 "알림 · 시스템 메시지" 규칙 추가.
- 확인: `flutter analyze` 0, `flutter test` 통과(컴포넌트 4 추가), `flutter build apk --debug` 성공. 기기 확인 전 — 확인 항목: AI 키 저장/삭제 시 아래 흰 알약 토스트 / 키 테스트 결과 배너 / 용어 한도 안내 배너 / 기록 · 언어 검색 빈 상태 / PIN 오류 / Gemini 실패 상태에서 번역 시 오버레이 토스트(시스템 Toast가 아님).
- 새 의존성 없음. 코드 변경: Flutter lib/core/ui · features 화면, 네이티브 `OverlayToast.kt` 추가 · `TranslatorService.kt` 수정, ARB 문구 2개.

## 학습 화면 정리 · 게임 효과 · 단어 조립 끌어 넣기 (AD-15, #143)
- 설계 D-062. 단어 편집 시트는 단어 · 뜻만 보이고 발음 · 품사 · 문맥 뜻 · 예문은 "+ 발음" 같은 칩을 눌러 펼친다(값이 있으면 처음부터 보임). 테스트 · 게임 시작 · 진행 · 결과 화면을 `study_widgets.dart` 공통 조각(시작 헤더 · 방식 카드 · 진행 · 문제 카드 · 정답 띠 · 결과 카드)으로 맞춤.
- 게임 효과: 하강형 타이핑(블록 깨짐 조각 · 콤보 · 목숨 잃으면 화면 흔들림 · 바닥 가까우면 붉어짐 · 햅틱), 선 잇기(맞으면 양쪽 블록 조각, 틀리면 흔들림), 테스트(오답 흔들림 · 정답 팝 · 햅틱), 결과(높은 점수면 축하 조각).
- 단어 조립: 끌어 넣기가 기본, 누르기도 가능. 완성 칸에 끌어 넣고(끼울 자리 벌어짐), 놓은 카드를 끌어 순서를 바꾸거나 카드 더미로 끌어 빼고, 글자 정렬형도 같은 방식(빈 칸 표시). 글자가 많아 옆으로 밀릴 때 아래에 잡기 쉬운 스크롤 막대.
- 확인: `flutter analyze` 0, `flutter test` 통과(끌어 넣기 · 콤보 · 선택 항목 펼침 테스트 추가), `flutter build apk --debug` 성공. 기기 확인 전 — 확인 항목: 단어 추가 시트 칩 / 하강형 타이핑 효과 · 콤보 / 단어 조립 끌기 · 눌러 채우기 · 스크롤 막대(긴 단어) / 테스트 오답 흔들림 · 결과 축하.
- 새 의존성 없음.

## 학습 게임 다듬기 (AD-16, #145)
- 설계 D-063. 선 잇기: 블록 가장자리에 이음 동그라미, 선 양 끝에 속이 빈 동그라미(맞으면 초록, 틀리면 빨강). 하강형 타이핑: 전송 버튼 + 엔터(키보드 유지), 직접 낸 오답은 입력창 · 화면 흔들림과 진동. 암기 테스트: 정답을 맞았을 때도 틀렸을 때도 "정답" 라벨 + 큰 글씨 카드로, 4지선다는 정답 카드에 "정답" 배지. 단어 조립: 조각 고르기(빈 칸 + 조각 더미, 함정 조각) / 글자 순서 맞추기(섞인 글자 한 줄, 끌어 자리 바꾸기 · 두 글자 차례로 누르기, 더미 없음)로 구분하고 방식 설명 문구도 달리함.
- 확인: `flutter analyze` 0, `flutter test` 통과. 기기 확인 전 — 확인 항목: 선 잇기 동그라미 / 하강형 전송 · 엔터 · 오답 흔들림 / 테스트 정답 표시 / 조립 두 방식 차이.
- 새 의존성 없음.

## 하강형 난이도 · 시간, 카드 크게, 옵션 빼기 (AD-17, #147)
- 하강형 시작 화면에 난이도(쉬움 0.7배 / 보통 / 어려움 1.45배: 낙하 속도 · 블록 간격)와 제한 시간(없음 / 1 · 2 · 3분) 선택, 진행 중 남은 시간 표시, 시간이 다 되면 종료. 오답 띠 제목을 "오답이에요"로. 카드 학습 카드는 화면 높이의 약 절반 이상으로 키움. 단어 편집 시트의 선택 항목에 ×를 두어 비우고 접어 추가하기 전으로 되돌림.
- 확인: `flutter analyze` 0, `flutter test` 통과(난이도 · 시간 · 빼기 테스트 추가). 새 의존성 없음.

## 단어 정답률 기록과 단어장 정렬 · 필터 (AD-18, #149)
- 설계 D-064. 단어마다 맞힌 횟수 · 푼 횟수를 저장(Room v3 자동 마이그레이션, 열 2개). 암기 테스트 · 선 잇기 · 단어 조립은 문제를 풀 때마다, 하강형 타이핑은 판이 끝날 때 기록. 단어장 상세: 단어 카드에 정답률 배지, 상단에 전체 정답률, 정렬은 팝업 메뉴(최신순 · 오래된순 · 이름순 · 정답률 높은순 · 낮은순), 필터 버튼(전체 · 안 푼 단어 · 50% 미만 · 50~80% · 80% 이상). 단어장 목록 카드에도 정답률.
- 확인: `flutter analyze` 0, `flutter test` 통과(정렬 · 필터 · 기록 테스트 3개 추가), `flutter build apk --debug` 성공(Room 마이그레이션 · Pigeon 재생성 포함). 기기 확인 전 — 확인 항목: 기존 단어가 업데이트 후에도 보임 / 테스트 · 게임 후 정답률 변화 / 정렬 팝업 · 필터.
- 코드 변경: 네이티브 `VocabularyDatabase.kt` · `VocabularyRepository.kt` · `HistoryDatabase.kt`(v3) · `Mappers.kt` · `HostApis.kt`, Pigeon `translator_api.dart` 재생성, `schemas/3.json` 추가. 새 의존성 없음.

## 하강형 낙하 속도 조절 (AD-19, #151)
- AD-17의 난이도 · 제한 시간을 없애고, 시작 화면의 슬라이더로 낙하 속도를 0.5배~2.0배(0.1 단위)로 조절. 블록이 나오는 간격에도 같은 배율. 판이 진행될수록 빨라지는 것은 그대로 위에 곱해짐.
- 확인: `flutter analyze` 0, `flutter test` 통과(속도 배율 테스트로 교체). 새 의존성 없음.

## 카드 가운데 정렬 (AD-20)
- 카드 학습의 카드와 안내 문구를 진행 막대 아래 남은 공간의 세로 가운데에 둠(카드는 화면 높이의 약 46%). analyze 0, test 통과.

## 정답·오답 표시 대비 수정 (AD-21)
- 다크 모드에서 errorContainer(연한 분홍) 위에 밝은 글자가 얹혀 "오답이에요"가 안 보이던 문제: 정답/오답 배경을 primary/error 16% 투명으로 통일(`studyFill`), 테스트 · 조립 · 선 잇기 · 하강형 위험 블록에 적용. 암기 테스트는 결과 띠를 문제 카드 바로 아래(보기 위)에 표시. analyze 0, test 통과.

## 단어 수정 (AD-05 · AD-06, #157, 묶음 브랜치 batch/wordbook-polish)
- 단어장 상세의 단어 ⋮ 메뉴에 "단어 수정", 단어 상세에 "단어 수정" 버튼. 단어 추가 시트를 수정 모드로 재사용(단어장 선택 없이 기존 내용 채움). 단어 · 뜻 · 발음 · 품사 · 문맥 뜻 · 예문을 고칠 수 있고, 외운 표시 · 정답률 · 저장 시각 · 출처 앱 · 언어는 유지. 같은 단어장의 다른 단어와 겹치게 고치면 저장하지 않고 안내.
- 코드 변경: Pigeon `VocabularyHostApi.updateWord` 추가(재생성), 네이티브 `VocabularyDatabase.kt`(`editWord`) · `VocabularyRepository.kt` · `HostApis.kt`, Flutter `UpdateWord` 유스케이스 · 시트 · 화면, ARB 문구 3개. 새 의존성 없음.
- 확인: `flutter analyze` 0, `flutter test` 통과(수정 테스트 추가), `flutter build apk --debug` 성공. 기기 확인 전.

## 단어장 여러 개 선택 학습 (AD-07, #159, 묶음 브랜치 batch/wordbook-polish)
- 학습 시작 화면에서 단어장을 여러 개 골라(시트에서 체크, 하나 이상 필수) 카드 학습 · 테스트 · 선 잇기 · 하강형 · 조립을 한 번에 진행. 선택한 단어장의 단어를 합쳐 쓰고, 테스트의 문제 수 · 오답 보기도 합친 단어 기준(선택에 없는 단어장에서 보기를 채움). 정답률 기록은 단어(id)별 그대로.
- 코드 변경: 도메인 `WordbookSelection`(값 비교, family 인자) 추가, 유스케이스 5개 파라미터 `wordbookId` → `selection`, 뷰모델 · 화면 · 라우터(`/learning/test/1,2`처럼 id를 쉼표로 이음), 다중 선택 시트, ARB 문구 2개. 새 의존성 · 네이티브 변경 없음.
- 확인: `flutter analyze` 0, `flutter test` 통과(여러 단어장 문제 · 선택 동등성 테스트 추가), `flutter build apk --debug` 성공.

## 선택 항목 × 위치 · 정답률 갱신 (AD-22)
- 단어 편집 시트: 선택 항목 입력칸 위에 이름 줄을 두고 오른쪽 끝에 ×(추가 · 수정 시트 공통). 전체 정답률: 단어장 상세가 열릴 때 단어장 목록을 다시 읽도록 고치고(오래된 값이 남던 문제), 정답률을 단어당 최근 10번 기준으로 계산(10번을 넘기면 지난 기록을 9/10로 줄이고 새 결과를 더함). analyze 0, test 통과, 디버그 빌드 성공.

## Groq 번역 엔진 (NA-13, #167)
- 설정 > AI 번역 설정에 Gemini · Groq 탭을 두고 엔진별로 키를 붙여 넣기 · 보기 · 수정 · 삭제 · 테스트. 설정 엔진 목록과 빠른 설정 버블의 엔진 선택에도 "내 Groq 키"가 나온다(연령 확인 + 키가 있어야 선택). 실패 시 ML Kit 대체와 안내는 기존 그대로. 단어 사전 카드(AD-02)도 Groq 선택 시 Groq로 풀이한다.
- 코드 변경: Pigeon(`EngineType.groq`, 키 API에 엔진 인자, 재생성), 네이티브 `GroqTranslationEngine` · `GroqKeyTester` · `GroqDictionary`, `ApiKeyStore`(엔진별 항목), `Engine.GROQ`/`isAi`, 서비스 · 오버레이 · 결과 시트 · 문자열, Flutter 키 유스케이스 · `ApiKeyViewModel`(엔진 인자) · 설정 화면 · ARB. 새 의존성 · Manifest 변경 없음.
- 확인: `flutter analyze` 0, `flutter test` 통과, 네이티브 단위 테스트(Groq 엔진 · 키 테스트 · 사전) 통과, `flutter build apk --debug` 성공. 실제 Groq 키로 호출은 사용자 키가 필요해 기기 확인 전.

## AI 엔진 사용 순서 (NA-13, #169)
- 설정 > AI 번역 설정에 "1순위 엔진" 팝업(Gemini / Groq, 키 둘 다 있을 때만). 1순위 실패 시 다른 AI 엔진 → ML Kit 순으로 넘어간다. 빠른 설정 버블에서 고른 엔진 = 1순위(D-067).
- 코드 변경: 네이티브 `TranslatorService.translationEngine`(FallbackTranslationEngine 이중), Flutter `ai_engine_order_card.dart` · `AiSetupScreen`, ARB 3개. 새 의존성 · Pigeon · Manifest 변경 없음.
- 확인: analyze 0, flutter test · 네이티브 단위 테스트(2단계 전환 테스트 추가) 통과. 기기 확인은 키 두 개가 필요해 안 함.

## 키 상태 갱신 정리 (NA-13, #171)
- 버그: PIN 분실 초기화 뒤 AI 설정 화면의 입력창에 지운 키가 그대로 남던 문제. 원인은 `reset()`이 `ref.invalidate`만 하고 기다리지 않아, 다시 읽는 동안 이전 값이 남은 채 화면이 입력창을 다시 채운 것.
- 정리: 모든 AI 엔진의 키를 다시 읽고 끝날 때까지 기다리는 `reloadApiKeys`를 한 곳(`api_key_view_model.dart`)에 두고 reset이 쓴다. 키를 쓰는 엔진 목록 `aiKeyEngines`를 한 곳으로 모아 화면 · 1순위 카드가 같이 쓴다. 화면은 다시 읽는 중의 값으로 입력창을 채우지 않는다. 엔진 · 빠른 설정 · 옵션은 이미 네이티브 설정 이벤트 하나로 갱신되어 따로 고칠 곳이 없었다.
- 코드 변경: 뷰모델 2개 · AI 설정 화면 · 1순위 카드 · 테스트 1개 추가. 네이티브 · 의존성 변경 없음. 확인: analyze 0, test 통과, 디버그 빌드 성공.

## Gemma 온디바이스 번역 엔진 (NA-13, #174)
- 한 일: 기기 안에서 도는 Gemma 3 1B 번역 엔진(MediaPipe LLM Inference)을 AI 엔진 순서에 추가. 모델 받기(이어받기 · 진행률 · 취소 · 삭제) · Hugging Face 토큰 · 기기 메모리 확인 · 설정 화면 `Gemma 모델 관리`. D-068 참고.
- 확인: `flutter analyze` 0, `flutter test` 전체 통과(Gemma 뷰모델 · 엔진 선택 테스트 추가). Kotlin 단위 테스트(`GemmaTranslationEngineTest` · `GemmaModelManagerTest`)는 작성했지만 이 환경에 Android SDK가 없어 실행하지 못했다. 네이티브 컴파일 · 실기기 번역은 확인 전.
- 남은 일: 실기기(RAM 8GB)에서 모델 받기 → 번역 속도 · 품질 · 발열 확인, 모델 파일 주소(`GemmaModelSpec.DEFAULT`) 검증, 필요하면 LiteRT-LM으로 이전.

## 글자 인식 누락 · 작은 글자 잡음 (NA-09, #178)
- 한 일: 인식 입력 상한 2000px, `OcrTinyTextFilter`(아주 작은 줄 · 짧은 라틴 조각 거르기) 추가. D-070 참고.
- 확인: Kotlin 단위 테스트(`OcrTinyTextFilterTest`)를 작성했지만 이 환경에 Android SDK · Gradle 래퍼가 없어 컴파일 · 실행하지 못했다. 실기기 확인 전.
- 남은 일: 실기기에서 작은 글자 누락 · 그림 속 잡음 비교, 기준값 조정, PaddleOCR 비교.

## 한 단어를 여러 단어장에 넣기 (AD-05, #186)
- 구조(사용자와 정함): **공유 단어 + 단어장별 진도 + 뜻 여러 개**. 단어(`vocabulary_words`: 글자 · 발음 · 품사 · 언어쌍)는 하나만 저장하고, 뜻은 `word_meanings`에 여러 개(첫 뜻이 대표), 단어장에 든 관계는 `wordbook_words`(단어장 ↔ 단어, 다대다)에 두며 **외움 · 정답률은 이 연결 표에서 단어장마다 따로** 쌓는다. 어느 단어장에도 안 남은 단어는 지운다.
- DB 3 → 4(연결 표, `MIGRATION_3_4`) → 5(뜻 표 + 단어장별 진도, `MIGRATION_4_5`). 둘 다 직접 쓴 마이그레이션이고 단어 id를 유지한다. 기존 단어는 뜻 1개로 옮겨지고, 외움 · 정답률은 그 단어가 든 단어장에 그대로 붙는다. 마이그레이션 전에 같은 글자가 다른 단어장에 따로 있던 단어는 합치지 않는다.
- 저장: 같은 단어(글자 · 언어쌍)가 이미 있으면 새로 만들지 않고 그 단어를 이 단어장에도 넣는다. 새 뜻이면 앱 직접 추가 · 기록에서 추가는 "뜻을 추가할까요?"로 묻고, 이 단어장에 같은 뜻까지 있으면 막는다. 오버레이에서 저장할 때는 묻지 않고 새 뜻을 자동으로 더한다.
- 화면: 단어 상세에 뜻 목록(뜻마다 고치기 · 지우기, 마지막 뜻은 못 지움) · 뜻 추가 · 단어장별 진도, 단어 메뉴 · 상세에 "다른 단어장에도 넣기", 목록의 삭제는 "이 단어장에서 빼기"(마지막 단어장이면 단어도 삭제), 상세의 삭제는 모든 단어장에서 삭제. 편집 시트 높이는 화면의 85%로 고정.
- 학습 · 테스트 · 오늘의 단어: 여러 단어장을 같이 골라도 같은 단어는 한 번만 쓰고, 푼 결과는 그 단어를 가져온 단어장의 진도에 쌓인다. 게임 · 테스트는 대표 뜻만 쓴다.
- Pigeon: `getWordWordbookIds` · `addWordToWordbook` · `removeWordFromWordbook` · `getWordProgress` · `findSameWord` · `addWordMeaning` · `updateWordMeaning` · `deleteWordMeaning` 추가, `moveWord(id, from, to)` · `setMemorized(wordbookId, ...)` · `WordAnswer.wordbookId`로 변경, `VocabWord.meanings` 추가.
- 확인: `flutter analyze` 0, `flutter test` 전체 통과(뜻 추가 확인 · 단어장별 진도 · 중복 제거 테스트 추가). 이 환경에 Android SDK가 없어 Kotlin 컴파일 · Room 쿼리 검증 · 마이그레이션 실행 · `schemas/.../4.json`, `5.json` 생성은 못 했다.
- 추가(사용자 요청): 단어를 처음 만들 때 뜻을 여러 개 입력(뜻마다 문맥 뜻 · 예문), "이 단어장에 이미 있는 단어예요" 안내 문구, **전체 단어 화면**(단어장 목록 위 오른쪽 아이콘 → `/vocabulary/words`: 모든 단어장의 단어를 한 단어씩 검색 · 정렬 · 필터, 든 단어장 표시, 여러 뜻이면 "외 n개", 정답률은 든 모든 단어장의 진도를 합침), 단어 상세에 전체 정답률. 전체 단어는 기존 단어장별 조회를 Dart에서 합쳐 만들어 네이티브 변경은 없다.
- 남은 일: PC에서 빌드해 스키마 파일 커밋, 기존 데이터가 있는 기기에서 업데이트해 마이그레이션 확인, 단어장 상세 목록에서 뜻이 여러 개임을 표시.

## 시안 대조 감사 · 어긋남 수정 (#201)
- 계기: 사용자가 단어장 통계 색 · 편집 화면 · 번역 설정 분리 · 달력 채움이 시안과 다르다고 지적. 보드 90장의 제목 · 설명 글을 한 장씩 대조해 [docs/design-audit.md](design-audit.md)에 정리했다 (고침 / 맞음 / 후속).
- 고친 것: 단어장 상세 요약 색(단어장 색), 단어 수정 전체 화면, 새 단어장 · 단어장 편집 전체 화면(`WordbookFormScreen`: 이름 · 색 · 아이콘 · 언어 태그), ⋮ 팝업 메뉴(`AppMenu`, 단어장 · 단어 줄), 단어 정렬 · 보기 방식(단어만/뜻만) 시트, 설정 허브 + 번역 설정 화면 분리, 학습 달력 칸 채움.
- 코드 변경: `lib/core/ui/app_menu.dart` 추가, `WordbookFormScreen` · `word_view_mode.dart` 추가, 라우트 `/vocabulary/new` · `/vocabulary/book/:id/edit` · `/settings/translate`, `WordbooksViewModel.setColor` → `saveStyle`, ARB 문구 추가. 새 의존성 · Pigeon · Manifest · DB 변경 없음.
- 확인: analyze 0, test 전체 통과(단어장 화면 테스트 갱신), 디버그 APK 빌드 성공. 기기에는 설치했으나 잠금(PIN) 상태라 화면 확인은 못 했다.
- 남은 일: [design-audit.md](design-audit.md)의 "후속" 표 (기능이 없어 제외한 항목, 사용자 결정 필요).

## 학습 범위 · 오답 단어장 · 단어 만들기 (AD-07, #203)
- 시안 "학습 시작 · 학습 단어장 선택" 기준. 학습 시작에 **학습 범위**(전체 | 일부만, −10 − N + +10) 추가: 일부만이면 고른 단어 중 N개를 무작위로 뽑는다 (`WordbookSelection.limit`, 경로 `?n=N`, `_wordsOf`에서 처리).
- **오답 단어장**: 단어장 선택 시트 맨 위 자동 항목(틀린 적 있고 아직 못 외운 단어, 외우면 빠짐). 가상 id `WordbookSelection.wrongBookId`(-1), 다른 단어장과 섞지 않는다. 기존 `recentWrongWords` 조회(`lastWrongAt`)를 그대로 써서 DB · Pigeon 변경 없음. 게임 · 테스트 시작 화면은 `summarizeSelection`으로 단어 수를 세고 제목에 "오답 단어장"을 쓴다.
- **단어 만들기** 타일: 학습 유형 끝에 두고, 누르면 새 단어 추가 전체 화면을 연다(저장 후 단어 수 갱신).
- 코드 변경: `vocabulary.dart` · `vocabulary_usecases.dart` · `router.dart` · `learning_start_screen.dart` · `vocabulary_sheets.dart` · `selection_summary.dart`(신규) · `wrong_words_view_model.dart`(`wrongWordCount`), ARB 추가, 테스트 3개(`learning_scope_test.dart`). 새 의존성 · Pigeon · DB · Manifest 변경 없음.
- 확인: analyze 0, test 통과, 디버그 APK 기기 설치 후 학습 시작 화면(범위 · 단어 만들기 → 저장 → 단어 수 갱신) 확인. 오답 단어장 항목은 기기에 틀린 기록이 없어 단위 테스트로 확인.
- 남은 일: 결과 화면 "틀린 단어 다시 풀기"(틀린 단어만 재시험).

## redesign/188-overall: 결과 화면 "틀린 단어 다시 풀기" (AD-09)
- `WordTestViewModel.retryWrong()`: 틀린 문제만 다시 낸다. 결과 하단 버튼을 "틀린 단어 다시 풀기"(틀린 게 있을 때) + "확인"으로 시안에 맞춤.
- 테스트: `learning_scope_test.dart` 추가. analyze 0 · test 통과.

## redesign/188-overall: 전체 단어 화면 (WordListAll · WordListSearch)
- 전체 단어: 단어장별 묶음(띠 제목 + 개수). 검색하면 "단어장 N"(탭하면 단어장) + "단어 N" 두 묶음, 일치 글자는 강조색.
- 미구현: 최근 검색어 · 언어 칩(WordbookSearch), 내 단어장 전용 목록(WordListMine) — 저장소 · 결정 필요.

## redesign/188-overall: 학습 목표 시트 (GoalTime · GoalAuto · GoalCount)
- 학습 시간 목표는 시 · 분 휠(분 5분 단위, 최소 5분), 종류별 안내 문구. 달력 · 이 날만 목표는 기록 화면에 이미 있음.

## redesign/188-overall: 번역 설정 값 선택 시트 (SheetCapture · Display · Size · Opacity · ShowDelay · CloseDelay)
- 번역 설정의 분절 버튼 · 슬라이더를 "제목 + 현재 값 ›" 줄로 바꾸고, 누르면 선택 시트(설명 포함) 또는 슬라이더 시트(+확인)가 열린다. `setting_sheets.dart` 추가.

## redesign/188-overall: 온보딩 4장 · 학습 목표 단계 (Onboarding2~4 · OnboardGoal)
- 소개 4장(번역 · 영역 선택 · 단어장 · 학습, 마지막 장 "시작하기") → 언어 선택("다음") → 권한 → **학습 목표 단계**(`OnboardingGoalScreen`, `/onboarding/goal`: 자동 집계 3개 켜고 끔 · 목표치 5개/10분/1회, 추천 직접 체크 목표, "나중에 하기") → 홈.
- 미구현: 언어 선택의 원문(번역할 언어) 선택 — 기능 없음, 사용자 결정 필요.

## redesign/188-overall: 오늘의 단어 (AD-14, 시안 "홈")
- 퀴즈형 카드 → 아이콘 버튼 둘(다른 단어 · 발음 듣기) + 가로로 넘기는 단어 3개 + 쪽 점. 외우지 않은 단어 먼저.
- 발음 듣기: Pigeon `SpeechHostApi` 추가(Android TextToSpeech, Manifest에 TTS_SERVICE queries). 글자 크기 규격 `AppType` 추가.

## redesign/188-overall: 시안 보드 1:1 재작업 (FL-01 ~ FL-13 · AD-04 ~ AD-23 · NA-13 · NA-17 · NA-19, PR #205)
- 보드 HTML/CSS를 화면마다 대조해 홈 · 단어장 · 설정 · AI · 학습 · 게임 · 기록 · 학습 목표 · 온보딩 · 설정 시트 · 오버레이 결과 시트 · 플로팅 메뉴를 다시 맞췄다. 보드별 결과는 [design-audit.md](design-audit.md), 모양만 있는 항목은 [ui-only.md](ui-only.md), 결정은 D-078 · D-079.
- 코드 변경: Flutter 화면 · core/ui · ARB, Pigeon(`SpeechHostApi` 등), Manifest(TTS queries), 네이티브 오버레이(Compose) · `colors.xml`. 앞 커밋별 내용은 PR 커밋 목록.
- 확인: `flutter analyze` 0, `flutter test` 통과, `flutter build apk --debug` 성공, 네이티브 단위 테스트 234개 중 233개 통과.
- 알려진 문제(이번 변경 전부터): `GemmaModelManagerTest.kt`가 `com.sun.net.httpserver`를 못 찾아 테스트 소스가 컴파일되지 않는다(그 파일을 빼고 실행). `CancellableHttpTest` 1개가 "Socket closed"로 실패.
- 남은 일: 기기에서 오버레이(결과 시트 · 플로팅 메뉴) 화면 확인, 위 네이티브 테스트 2건 수정, 외부 AI 키의 "고급 설정" 유지 여부 결정.

## redesign/188-overall: 주 고르기 시트를 공통 달력으로 (FL-01, AD-23, PR #205)
- 홈 주간 칸의 "주 고르기" 시트가 주 목록 대신 기록 탭의 `GoalCalendar`를 그대로 쓴다. 날짜를 누르면 그 날이 속한 주로 넘어간다 (D-080).
- 변경: `goal_widgets.dart`(`highlighted` · `enabled` · `firstWeekday` 인자 추가, 기본값은 전과 같음), `week_strip.dart`, ARB `homeWeekPickHint`.
- 확인: analyze 0 · flutter test 통과(`week_pick_test.dart` 추가) · 스크린샷 `73_sheet_week`.
- 기기(R3CR200X50V, USB) 업데이트 설치 후 확인: 시트의 달력 표시, 11월 18일을 누르면 11월 16–22일 주로 이동.

## redesign/188-overall: 다크 모드 층 구분 확인 (FL-07, PR #205)
- 시안 "다크 모드 색 토큰": 다크는 그림자를 빼고 표면 색 차이와 구분선(`#2F3A34`)으로 층을 나눈다. 떠 있는 카드 · 헤더 · 탭바 · 확인창 · 메뉴는 이 값 그대로였다.
- 고침: 보통 `AppCard` 테두리가 옅은 `--line2`였던 것을 `--line`으로(`cardEdgeColor`), 언어 선택 팝업에 다크 테두리, 온보딩 모형의 흰 칸 두 곳에 다크 테두리.
- 시안 값 자체의 한계(바꾸지 않음, 사용자 결정 필요): 대비가 카드/바탕 1.11:1, 구분선/카드 1.38:1로 낮고, 아래 시트(`--surface2`) 안의 카드(`--surface`)는 시트보다 어두워 가라앉아 보인다.
- 확인: analyze 0 · flutter test 통과 · 다크 스크린샷 74~77.

## redesign/188-overall: 단어 수정 · 단어장 상세 손보기 (AD-03, AD-05, AD-06, PR #205)
- 예문을 뜻마다 선택으로(D-081), 첫 뜻 삭제 시 예문 덮어쓰기 버그 수정, 단어장 고르기를 내 단어장 목록 재사용으로, 단어장 상세의 정렬 · 보기 방식을 칩으로(D-082).
- 확인: analyze 0 · flutter test 통과(예문 · 고르기 · 칩 테스트 추가) · 스크린샷.
- 남은 일: 시안 캔버스의 WordEdit · WordbookDetail · WordbookMenu 보드 반영(사용자 결정).

## redesign/188-overall: 번역 엔진 우선순위 (NA-11, FL-06, PR #205)
- ML Kit도 순서 변경, AI 켜고 끄기, 준비 전 AI 흐리게(D-083). 네이티브 설정 · Pigeon(`setEngineOrder` · `setEngineEnabled`) · 엔진 연결 · 빠른 설정 표시.
- 확인: analyze 0 · flutter test 통과 · 네이티브 테스트(EnginePlanTest 포함; 기존 문제 2건 제외) · 스크린샷.
- 남은 일: 폰에서 실제 번역으로 ML Kit 우선 / AI 우선 확인, 시안 EnginePick 보드 반영.

## redesign/188-overall: 단어장 상세 → 학습 시작 (AD-05, AD-07, PR #205)
- "테스트 보기"가 그 단어장을 고른 학습 시작을 연다(D-084). 확인: analyze 0 · flutter test 통과 · debug 빌드.

## redesign/188-overall: 연 · 월 고르기를 휠로 (AD-23, PR #205)
- 화살표 + 12칸 대신 연도 · 월 휠 두 개. 휠은 `core/ui/app_wheel.dart`(`AppWheel`, `AppWheelRow`)로 꺼내 "학습 시간" 시트와 같이 쓴다.
- 제한 규칙은 그대로: 기록 탭은 이번 달까지, 홈 주 고르기는 볼 주가 있는 달, 목표 설정은 이번 달부터. 고를 달이 없는 해는 휠에 없고, 못 고르는 달에서 멈추면 가까운 달로 간다. 연도 휠 범위는 2000년 ~ 올해+10.
- 확인: analyze 0 · flutter test 통과(휠 테스트로 교체) · 스크린샷. pubspec · Gradle · Manifest · Pigeon 변경 없음. ARB `recordPrevYear/NextYear` → `recordYearWheel/MonthWheel`.
- 다크 모드 층 구분은 지금 값(구분선 `#2F3A34`)을 유지하기로 함.
- 시안 캔버스(버전 1796362175-dd03): "연 · 월 고르기" 보드를 휠로 바꾸고 메모 갱신, "학습 시간" 보드에 남아 있던 앱에 없는 120×120 네모 삭제.

## 문의하기: 현재 상태 (FL-06, PR #205)
- 메일 앱을 열어 보내는 방식이 기기에서 동작하는 것을 사용자가 확인함.
- 앱에서 바로 보내기(Apps Script)는 서버를 도입할지 정할 때까지 보류. 스크립트 미배포, `contact.properties`의 `endpoint`가 비어 있으면 메일 앱 방식을 쓴다.

## 푼 결과가 화면에 바로 반영되도록 (AD-22, #161)
- 원인: 테스트 · 게임 화면은 단어장 상세 위에 쌓여 있어서, 끝내고 돌아와도 상세 · 단어장 목록 · 단어 상세가 다시 만들어지지 않아 정답률이 이전 값 그대로였다(열릴 때만 다시 읽던 앞선 수정으로는 부족).
- 수정: 푼 결과를 쌓은 뒤 단어장 목록 · 단어장 상세 · 전체 단어 · 단어 상세 · 단어별 진도를 무효화해 다시 읽게 한다(`record_answers.dart`, 4개 학습 ViewModel이 공통 사용). × 위치는 앞선 수정(c537fe6)에서 이미 이름 줄 오른쪽 끝. analyze 0, test 통과. 기기 확인 항목: 테스트 · 게임을 한 뒤 돌아오면 단어장 정답률 · 정렬이 바로 바뀜.

## 온디바이스 번역 AI 런타임 PoC (NA-27, #246)
- llama.cpp(b13647) + JNI(`hymt_jni.cpp`) + `HyMtRuntime` · `HyMtTranslationEngine` 추가. 설정 · 서비스에는 아직 연결하지 않음(엔진 선택 UI는 PoC 보고 후).
- 변경: `android/app/build.gradle.kts`(externalNativeBuild · useLegacyPackaging), `.gitmodules`, `src/main/cpp/*`, `translate/HyMt*.kt`, `EngineId.HYMT`, 디버그 수신기(debug 소스셋 · Manifest). pubspec · Pigeon 변경 없음.
- 확인(Galaxy Note20, 디버그 빌드, 앱이 켜져 있을 때): 한→영 "Would you like to save the changes?", 한→일 "変更内容を保存しますか？" 등 정상 종료. 문장당 약 1.7~2.3초, 모델 로드 약 6.6초(처음 12~16초). 앱이 백그라운드로 내려가면 프로세스가 죽어 매번 다시 읽음.
- 단위 테스트: 엔진 · ML Kit 대체 추가분 통과, analyze 0. 기존 `GemmaModelManagerTest` · `CancellableHttpTest`는 이 PC의 `com.sun.net.httpserver` 문제로 실패(이 작업과 무관).
## OCR 인식 누락 · 오인식 개선 (#211)
- 기존: 후처리(#45) · 신뢰도 필터 · 작은 글자 필터(#178) · 색 반전 재시도(#21)는 있었다. 없던 것: 확대 · 대비 보정 재시도, 9→q/g 보정, 기호 줄 거르기.
- 추가: `OcrRetryPlan`(다시 읽기 판단) + `ScreenTextRecognizer.enhanced`(흑백 · 대비 · 확대), `OcrPostProcessor.fixLookalikes`(9→q/g, 6→b), `OcrSelection.isSymbolic`(기호투성이 저신뢰 줄 거르기).
- 확인: `:app:testDebugUnitTest --tests "*ocr*"` 통과. 기기 실측 전. 참고: `GemmaModelManagerTest`는 이 PC JDK에서 `com.sun.net.httpserver`를 못 찾아 컴파일 실패(이번 변경과 무관) — 해당 파일을 잠시 빼고 실행했다.
## 가로로 떨어진 글자 가르기 (#213)
- 증상: 홈 화면 앱 이름처럼 따로 놓인 글자가 한 줄(문장)로 묶여 번역됨.
- 수정: `OcrLineSplitter` — ML Kit 줄 안의 낱말 간격이 줄 높이의 1.2배 이상이면 별개 항목(블록)으로 가른다. `ScreenTextRecognizer.toBlocks`에서 적용.
- 확인: OCR 단위 테스트 통과. 기기 실측 전 (원인은 추정).
## 오버레이 영역 겹침 방지 · 정렬 (#215)
- 번역문이 길어 막을 늘릴 때 아래 막과 겹치지 않는 높이까지만 늘리고(`OverlayFontPlan.growLimits`), 그래도 안 들어가면 글자를 목표의 55%까지 더 줄인다.
- 번역문 정렬: 짧은 한 줄(영역 너비 ≤ 화면 50%)만 가운데, 여러 줄 · 넓은 줄은 왼쪽(`OverlayFontPlan.centered`). 기준값은 기기 실측 후 조정.
- 확인: overlay 단위 테스트 통과. 기기 실측 전.
## 영어 · 한국어가 섞인 블록 가르기 + 버려진 줄 로그 (#219)
- 원인 추정: 원문(영어)과 번역(한국어)이 번갈아 나오는 화면에서 두 언어 줄이 한 블록이면 블록 전체가 한국어로 판정돼 "이미 목표 언어"로 번역에서 빠진다. 기기 확인 전.
- 수정: `OcrScriptSplitter`(줄의 문자 체계가 바뀌는 곳에서 블록 나눔), `OcrBlockMerger`는 한글 ↔ 로마자 블록을 묶지 않는다.
- debug 로그: 읽었다가 필터에서 버려진 줄과 이유(신뢰도 · 작은 글자)를 `ScreenTextRecognizer` 태그로 남긴다 (`버려진 줄 (...)`).
- 확인: OCR 단위 테스트 통과, 컴파일 성공. 기기 실측 전.
- 구제(#219): 신뢰도 · 작은 글자 필터에서 버려진 줄(글자 3자 이상, 신뢰도 0.15 이상, 높이 8px 이상, 글자 비율 40% 이상)을 그 영역만 잘라 2~3배 확대해 다시 읽고(`OcrRescuePlan`, 최대 12줄), 신뢰도 0.6 이상으로 올라가면 살려 번역에 넣는다. 기기 실측 전.

## 첫 읽기 직후 로딩 막 (#221)
- 첫 읽기 결과로 글자 자리를 바로 계산해 로딩 막을 먼저 띄운다(`recognize`의 `onProvisional` → `onPending`). 구제(버려진 줄 다시 읽기)는 그 뒤에 수행하고, 언어 판별 뒤 최종 목록으로 바뀐다(번역할 게 없으면 막을 걷는다).
- 후속: 구제와 번역 겹치기, AI 엔진 부분 결과. 기기 실측 전.
- 병렬화(#222): 첫 읽기가 끝나면 구제와 별개로 그 결과부터 바로 언어 판별 · 번역을 시작한다(번역은 캐시에 쌓이고 부분 결과로 먼저 표시). 구제까지 끝난 최종 결과는 바뀐 블록만 새로 번역한다. 이미 목표 언어인 줄은 구제하지 않고 로딩 막도 띄우지 않는다. 기기 실측 전.

## 큰 영어 옆 작은 한글 풀이 가르기 (#222)
- 원인: 'Jessica From USA 미국에서 제시카'처럼 한 줄에 섞이면 한글 비율(약 0.36)이 0.3 이상이라 줄 전체가 한국어로 판정돼 번역 · 로딩 막에서 빠진다.
- 수정: `OcrLineSplitter`가 이웃 낱말의 문자 체계(한글 · 가나 · 한자 / 로마자)가 바뀌면 크기와 상관없이 그 자리에서 가른다. 영어 덩어리는 영어대로 번역하고 한글 덩어리는 그대로 둔다. 기기 실측 전.
- 참고: 바로 앞 커밋(첫 읽기 병행 번역)은 별도 이슈 없이 #222로 적혀 있다 — 실제 #222는 이 항목이다.

## 구제로 살아난 줄 바로 표시 (#224)
- 구제(버려진 줄 다시 읽기)에서 살아난 줄은 최종 결과를 기다리지 않고 그 즉시 언어 판별 → 로딩 막 → 번역 부분 결과로 올린다. 컨트롤러는 로딩 자리와 부분 결과를 덮어쓰지 않고 더한다(이전엔 두 번째 알림이 먼저 나온 번역을 지웠다).
- debug 로그: `구제 시도 N줄 → 살림 M줄`, 실패한 줄은 `구제 실패: [신뢰도 A→B ...]`. 기기 실측 전.

## 구제: 믿을 만한 줄은 바로 살리기 (#225)
- 실측 로그: `00 My comfort food is chicken soup.`(신뢰도 0.85, 17px)가 작은 글자 필터에서 버려지고 구제도 안 됐다. 구제 수락 조건이 "다시 읽은 신뢰도 > 원래 신뢰도"라 이미 높은 줄은 오를 여지가 없어 탈락했다. 살아난 줄 대부분이 0.78 이상이라 구제가 줄마다 약 130~170ms씩 순서대로 걸렸다.
- 수정: 원래 신뢰도 0.75 이상인 줄(크기 때문에만 버려진 줄)은 다시 읽지 않고 바로 살린다. 다시 읽는 줄은 신뢰도 0.6 이상이고 원래보다 0.05 넘게 떨어지지 않으면 살린다. 기기 실측 전.

## 줄 간격이 넓은 문단 묶기 (#223)
- 원인 추정: 교재처럼 줄 간격이 글자 높이와 비슷한(줄 높이 17px, 줄 피치 33px → 간격 약 0.94배) 문단은 `OcrBlockMerger`의 간격 상한 0.6배에 걸려 줄마다 따로 번역된다. 로그에는 병합 판단이 찍히지 않아 간격 측정은 스크린샷 기준 추정.
- 수정: 간격 상한을 1.3배까지 넓히되, 0.6배를 넘는 간격은 글자 높이 90% 이상 같고, 왼쪽이 줄 높이 절반 안에서 맞고, 앞 줄이 다음 줄보다 줄 높이 3배 넘게 짧지 않을 때만 묶는다(목록 · 메뉴 항목 보호). 기기 실측 전.
- 적응형 한도(#223): 화면에서 글자 높이가 비슷하고 왼쪽이 맞는 이웃한 줄 · 블록 쌍의 간격(줄 높이 대비)을 모아, 값이 3개 이상이고 절반 이상이 중간값 ±25% 안이면 그 중간값을 이 화면의 문단 줄 간격으로 본다. 그때는 넓은 간격 한도를 줄 간격×1.25(0.6~1.3배)로 조이고, 못 구하면 고정 1.3배(안전장치 포함). 3개, ±25%, 1.25배는 임시 값이라 기기에서 조정 필요.

## 낱말 간격 적응형 가르기 (#224)
- 원인 추정: `OcrLineSplitter`가 낱말 간격이 줄 높이의 1.2배 이상이면 다른 항목으로 갈랐다. 양쪽 정렬 문장은 낱말 사이가 고르게 넓어 낱말 단위로 쪼개질 수 있다.
- 수정: 한 줄에 간격이 3개 이상이면 중간값을 본다. 중간값의 2.5배 이상으로 튀는 간격만 1.2배 기준으로, 고르게 넓은 간격은 2.5배 이상일 때만 가른다(홈 화면 앱 이름처럼 훨씬 넓으면 여전히 가른다). 간격이 2개 이하면 기존 1.2배. 2.5배 · 2.5배는 임시 값이라 기기에서 조정 필요. 기기 실측 전.

## 문단 영역 안에 겹친 블록 흡수 (#225)
- 증상: 구제로 살아난 줄 · 흩어진 조각이 문단으로 합쳐진 큰 블록 영역 안에 따로 남아, 이미 번역된 문단 위에 작은 번역이 겹쳐 떴다 (`merge`는 위에서 아래로 이웃한 블록만 비교해, 합친 영역 안의 블록은 간격이 크게 음수라 못 묶었다).
- 수정: `OcrBlockMerger.absorbContained` — 다른 블록 영역 안에 60% 이상 들어가는 더 작은 블록은 글자 체계가 같고 글자 높이가 비슷하면 그 블록에 흡수하고 줄을 위에서 아래 순서로 합친다. 기기 실측 전. 60%는 임시 값.
- 본문 누락 여부: 스크린샷만으로는 확정 못 한다. 밑줄 빈칸 줄(`____(companies / ...)`)은 조각이 흩어져 읽혀 번역이 어색하다.

## 번역 막을 옆으로 넓히기 (#226)
- 번역문이 길어지면 막이 아래로만 커지거나 글자가 작아졌다. 이제 글자 크기마다 먼저 오른쪽으로 넓혀(원래 폭 → 한계, 6단계) 줄바꿈을 줄인 뒤에야 글자를 줄이고, 그래도 안 되면 넓힌 폭에서 아래로 늘린다(`fitText`).
- 오른쪽 한계(`OverlayFontPlan.growLimitsRight`): 세로로 막 높이의 30% 이상 겹치는 오른쪽의 가장 가까운 막 − 간격, 없으면 화면 끝. 번역하지 않고 남는 글자(이미 대상 언어 · 언어 모름)도 가로막도록 `TranslationOutcome.Translated.obstacles`로 자리를 넘기고, 아래로 늘리는 한계(`growLimits`)에도 같이 쓴다. 기기 실측 전.

## 작은 원문에서 번역문 크기 하한 낮추기 (#227)
- 증상: 교재처럼 원문이 아주 작은 화면에서 번역문이 원문보다 1.5배쯤 커져 막 밖으로 넘치고 잘렸다. 원인: 글자 크기를 원문 줄 높이의 0.8배로 정하는데 `MIN_SP`(10sp) 하한이 작은 원문의 크기를 끌어올렸다.
- 수정: `MIN_SP`를 10 → 6sp. 6sp는 임시 값이라 기기에서 가독성을 보고 조정(원문이 작으면 번역문도 작게 따라간다). 기기 실측 전.

## 막을 필요한 만큼만 넓히기 (#228)
- 옆으로 넓힐 때 폭을 6단계로 끊어 보면 필요보다 넓어질 수 있었다. 글자 크기마다 원래 폭에서 들어가면 그대로, 최대 폭에서 들어가면 이분 탐색(8회)으로 가장 좁은 폭을 찾는다. 기기 실측 전.

## debug 비교 로그 끄기 (#229)
- debug 빌드는 인식이 끝난 뒤 전처리 비교 로그(`compareVariants`)가 같은 화면을 3번 더 읽어, 이전 로그 기준 약 2.4초가 늘었다. 기본으로 끄고, 빌드 옵션 `OCR_COMPARE=true`로만 켠다(`$env:OCR_COMPARE="true"; flutter build apk --debug` 또는 gradle `-PocrCompare=true`), debug 로그에 `인식 총 Nms`를 남겨 다음 측정에 쓴다. release 빌드에는 원래 영향이 없다. 번역이 느려졌다는 체감의 상당 부분일 가능성이 있다(측정 전).

## 번역 막 여백 겹침 (#230)
- 실기기(교과서 검색 화면)에서 인접한 블록의 막이 서로 겹쳐 아래 막이 위 막의 글자를 가렸다. 원인: 막마다 붙이는 3dp 여백 때문에 원문 간격이 좁은 이웃 막이 처음부터 겹쳤고, `fitText`는 아래로 늘어나는 것만 제한했다.
- 수정: 처음 막 높이도 아래 이웃 막 위(`growLimits`)까지로 제한한다(원문 자체 높이보다는 줄이지 않음). 기기 재확인 전.

## 번역 막 크기 · 겹침, 단어표 누락 (#230, #231)
- 막: 같은 자리 중복 제거, 서로 파고든 영역 자르기, 이웃과의 간격에 맞춘 여백, 넓히기는 같은 단의 오른쪽 끝과 원래 폭 1.5배까지.
- 글자 크기는 화면 중앙값으로 모으지 않고 항목마다 원문 줄 높이를 따른다(30px 이하 1.0배 → 70px 이상 0.8배). 크기를 정한 뒤 남는 세로 공간으로 줄 간격을 원문 쪽으로 벌린다(최대 1.7배).
- 단어 하나뿐인 로마자 줄끼리는 문단으로 합치지 않는다. 공백이 없는 한중일 단어표는 아직 가르지 못한다.
- 구제: 신뢰도 0.75 이상은 상한 없이 바로 살리고, 다시 읽는 줄은 6개까지 4개씩 동시에. 작은 글자 필터는 글자만으로 된 단어(3자, 한중일 2자 이상)면 신뢰도 0.6부터 남긴다.
- 폰 화면에서 최종 확인은 아직이다.

## 줄마다 가장 잘 읽은 인식기 고르기 (NA-09, #232)
- 기기 측정 도구 `OcrBenchmarkTest`(androidTest): 정답을 아는 글을 크기 · 흐림 · 색 · 언어별로 그려 인식기별 · 전체 과정의 정확도, 누락, 잡음, 시간을 잰다. 약 40초.
- 약점: 자동 모드가 한 · 일 · 중 인식기로 읽고도 화면 전체에서 하나만 골라, 네 언어가 섞인 화면은 80줄 중 34줄만 맞았다.
- 수정: `OcrLineFusion`이 자리마다 (글자 수 × 신뢰도)가 가장 큰 결과를 고른다(D-095). 구제도 그 줄을 읽은 인식기로 다시 읽는다. 한중일 3~4자 줄의 신뢰도 하한 0.5 → 0.35. 다시 읽은 글이 이웃 줄까지 붙어 길어지면 버린다.
- 결과(SM 폰, 418줄): 정확 351 → 383, 누락 36 → 5, 글자 오류 6.5% → 1.6%, 섞인 화면 80줄 중 34 → 66. 시간은 27개 화면 합 12.4초 → 10.9초로 늘지 않았다. 그림 섞인 화면 4개의 잡음은 전후 모두 0줄(이 화면은 한국어 인식기만으로 끝났을 수 있어 약한 확인이다).
- 남은 오류: 겹친 획 빠짐(billing → biling, Illinois → Ilinois), 닮은 한자(接收 → 接攻), 20px 아래로 흐린 한중일 짧은 줄 누락. 그려 만든 화면이라 실제 앱 · 사진 화면 확인이 필요하다.
### 글꼴 · 크기 · 배치 · 위치별 측정 (#232)
- `OcrBenchmarkTest.variationsReport`: 바탕 조건(기본 글꼴 40px, 왼쪽 정렬)에서 한 가지씩 바꿔 158개 화면 · 930줄을 잰다. 약 75초. PC 글꼴은 저작권 때문에 저장소에 넣지 않고 폰 `/data/local/tmp/ocrfonts`에 넣어 쓴다(없으면 건너뜀). 공백 · 대소문자 · 줄 끝 마침표 차이는 맞은 것으로 센다.
- 정확한 줄: 글꼴 201/234, 작고 흐린 글꼴 156/234, 크기 163/186, 배치 215/228, 위치 47/48.
- 거의 영향 없음: 위치, 정렬, 줄 간격, 2단, 15도까지 기울기, 90도 누움, 밑줄, 그림자, 대부분의 고딕 · 굵은 · 기울인 글꼴.
- 약함: 필기체 · 손글씨 글꼴, 작고 흐린 얇은 글꼴 · 명조 · 굴림 · 고정폭, 자간을 아주 넓게(0.5) 벌린 글.
- 고친 것: 중국어 간체 줄을 일본어 인식기 결과가 이기던 일(간체를 알아본 결과를 1.4배로 쳐줌), 작은 한중일 3자 이상 줄의 하한 0.4, "OK" 같은 흔한 두 글자 버튼이 늘 빠지던 일. 158개 화면에서는 정확한 줄 수가 그대로이고 누락만 1줄 줄었다.
- 남은 오류는 대부분 인식기가 글자를 잘못 읽은 것이라 거르기 기준으로는 못 고친다. 사전으로 고치는 후처리가 다음 후보다.

## 영어 사전 보정 (NA-09, #235)
- `OcrSpelling`: `OcrPostProcessor` 다음에 돈다. 갈라진 낱말 붙이기("accomp anied")도 한다. 보정 규칙은 D-096.
- 측정(`OcrBenchmarkTest.spellingReport`, 규칙을 만들 때 쓰지 않은 문장 · 단어, 글꼴 8개, 같은 인식 결과에서 켜고 끔 비교):
  - 작고 흐린 영어 문장: 정확 71 → 92/128, 작고 흐린 영어 단어 101 → 109/128
  - 선명한 영어 문장 126 → 127/128, 단어 125 → 128/128, 스페인어 · 독일어 · 프랑스어 · 이탈리아어는 그대로
- 맞는 글을 바꾼 비율: 영어 기술 문서 약 11.5만 낱말 중 15개(일부는 원문이 잘린 조각), 다른 언어 11개 화면 문구 약 4,300낱말 중 0개. 단, 기술 문서에서 잘못 고치던 말(locale, modal 등)을 예외로 넣은 뒤의 값이다.
- 기존 측정도 나빠지지 않음: `variationsReport` 글꼴 201 → 203/234, 작고 흐린 글꼴 156 → 163/234, `measure` 399/424 그대로.
- 시간: 보통 몇 ms, 처음 한 번 사전을 읽을 때 약 90ms.
- 못 고치는 것: 다른 실제 단어로 읽힌 말(flights → lights), 이름, 세 글자 이하, 영어 외 언어.

## PaddleOCR 비교 시험 (NA-09, #237) — 앱에는 넣지 않음
- 방법: ML Kit이 찾은 줄 상자를 잘라 PaddleOCR 인식 모델(ONNX Runtime 1.23.2, CPU 4스레드)로 다시 읽음. 한글이 있는 줄은 `korean_PP-OCRv5_mobile_rec`, 나머지는 `PP-OCRv6_small_rec`(Apache-2.0). `OcrBenchmarkTest.paddleReport`, androidTest에만 있음.
- ML Kit(사전 보정 포함) 신뢰도 0.8 미만인 줄만 다시 읽고 Paddle 점수 0.9 이상이면 바꿨을 때, 정확한 줄:
  - 기존 시험 화면 1144 → 1253/1299, 새 글(규칙을 정할 때 안 쓴 글) 529 → 577/606
  - 중국어 91 → 129/130, 일본어 122 → 133/139, 한국어 316 → 326/338, 필기체 · 손글씨류 16 → 44/60
  - 맞던 줄이 틀리게 된 것 5줄 (1,905줄 중)
- ML Kit이 아예 못 찾은 8줄은 이 방법으로 살아나지 않아 위 줄 수에서 뺐다. 그림을 글자로 읽는 잡음이 느는지는 안 쟀다.
- 줄마다 중앙값 47ms. 다시 읽는 줄이 약 1/3이라 40줄 화면이면 0.6초쯤 는다(계산값). 모델 메모리 약 49MB, 여는 데 약 0.7초.
- 용량(arm64, 파일 크기 합): ONNX Runtime 19.4MB + 모델 21.2MB + 13.4MB = 설치 약 54MB, 압축하면 약 34MB. 모델을 처음 쓸 때 내려받으면 앱 자체는 약 19MB(압축 7MB).
- `PP-OCRv6_tiny_rec`(4.5MB)은 빠르지만(18ms) 영어를 더 틀리고 일본어를 못 읽어 제외.

## PaddleOCR 보조 인식 (NA-09, #239)
- `OcrSecondOpinion`(고르는 규칙) · `PaddleLineReader` · `PaddleRecognizer`(ONNX Runtime) · `PaddleModels`(받기 · 검사). `ScreenTextRecognizer`가 마지막에 부른다. 자동 번역에서는 새로 읽은 영역에만 돈다.
- 폰 측정(`secondReaderReport`, 앱과 같은 과정을 켜고 끔): 정확한 줄 953 → 1087/1148, 규칙을 정할 때 안 쓴 새 글 228 → 279/304. 그림뿐인 화면의 잡음 줄 2 → 2.
- 시간: 시험 화면당 평균 0.05~0.25초, 가장 오래 걸린 화면 0.9초. 모델은 폰에서 실제로 받아 7.5초 걸렸고 검사까지 통과.
- 앱 라이선스 화면에 PaddleOCR(Apache-2.0) · ONNX Runtime(MIT) 추가.
- 출시용 빌드가 R8에서 멈추던 문제(MediaPipe가 가리키는 protobuf 주석 없음)를 `proguard-rules.pro`로 고침. 출시용 앱은 빌드까지만 확인하고 폰에서 돌려 보지는 않았다.
- 남은 일: 모델 받는 상태를 보여 주는 화면, 힌디어 모델, 실제 앱 화면에서 확인.

## 외부 AI 번역 엔진 제거 (NA-13, #241)
- Gemma · Gemini · Groq 엔진과 설정 화면, 키 저장소, MediaPipe 라이브러리, 관련 문구 · 테스트를 지움 (D-098). 출시용 APK(arm64) 190.4MB → 155.4MB.
- 모델 받기 코드는 PaddleOCR(#239)이 쓰므로 `ModelDownloader`로 이름을 바꿔 남김. 테스트의 가짜 서버를 `ServerSocket`으로 바꿔 이 PC에서도 네이티브 테스트가 모두 돈다.
- 쓰는 곳이 없어진 `url_launcher` 패키지도 뺌.
- 받은 모델 파일(`files/models`)을 자동 백업에서 뺌 (크고, 다시 받을 수 있음).
- 남은 일: 직접 만든 AI를 붙이면서 말투 · 용어집 화면 다시 열기, 디자인 캔버스에서 엔진 · 키 화면 빼기.

## 온디바이스 번역 AI 켜기 · 모델 받기 (NA-27, #250)
- 설정 → 번역 설정 → "AI 번역": 켜기 스위치(기본 꺼짐) + "AI 모델 받기" 타일(용량 · 진행률 · 실패 안내 · 이어받기 · 설치 후 버전 표시 · 삭제). 받기 전 확인 창에 용량 · Wi-Fi · 남은 공간. 온보딩 뒤 안내 시트(1회). 문구 ko/en.
- 모델 관리는 manifest.json(버전 · 파일 주소 · 크기 · SHA-256) 기준 (D-100). Pigeon: `AppSettings.aiTranslation`, `setAiTranslation`, `AiModelHostApi`(getStatus · getDownloadInfo · startDownload · cancelDownload · deleteModel).
- 네이티브: `HyMtModelManager`(+`HyMtManifest`), `AiModelHostApiImpl`, `AppGraph.hyMtModels/hyMtRuntime`, `TranslatorService.engineFor`. 디버그 빌드는 localhost 평문 허용(adb reverse로 받기 시험).
- 변경: `build.gradle.kts`(manifest 주소 BuildConfig), `android/.gitignore`(ai-model.properties), 디버그 Manifest · network_security_config, `app_shell.dart`(안내 시트 호스트로 감쌈). pubspec 변경 없음.
- 확인: analyze 0 · flutter test 통과(위젯 · 뷰모델) · 네이티브 단위 테스트 통과 · 디버그 APK 빌드. 폰: 설정에 "AI 번역" 섹션 · "AI 모델 받기 약 1.1GB" 표시까지 확인(받기 → 켜기 → 번역 전체는 폰을 다른 작업과 같이 써서 아직 못 봄).

## 에뮬레이터 검증 · 덮어쓰기 가독성 (#252, 이슈 #225~#231 확인)
- 환경: Pixel_9 AVD를 새로 만듦(남은 `Pixel_9_2.avd/config.ini`를 복사, RAM 4GB, 다른 AVD는 그대로). 시험 화면은 PC에서 `python -m http.server` + `adb reverse tcp:8000` + Chrome으로 띄운 영어 교과서 모양 페이지(큰 글 · 작은 글 · 2단 칸 · 작은 3줄).
- 측정(API 37 에뮬레이터, 덮어쓰기 모드): 첫 번역 24.6초(ML Kit 모델 첫 로드), 이후 5.1~6.3초(OCR 4.9~6.2초가 거의 전부). 3초 기준은 에뮬레이터(GPU 없는 x86)에서 못 맞춤 — 실기기에서 다시 볼 것.
- 겹침: 라이트 · 다크 각 12막, `OverlayLayout` 로그로 막 사각형을 짝지어 검사 → 겹침 0건. 글자 잘림 없음(스크린샷). 목표 크기의 0.8배 밑으로 줄어든 막은 1개(아래 막에 가로막힌 작은 한 줄).
- 자동 모드: 화면이 안 바뀐 4분 + 90초 동안 OCR 추가 실행 0회. 서비스 프로세스 13분+ 유지, 앱 크래시 0 (`android.hardware` 쪽 SIGABRT는 에뮬레이터 시스템 HAL).
- 발견: 터치 통과 창은 Android 12+가 불투명도를 0.8로 제한하는데 막 색도 0.9라 실제 0.72 → 원문이 번역 뒤로 비침. 막을 불투명(1.0)으로 두어 상한만 적용(0.8)하고 번역 글자에 약한 그림자를 둠. 창 상한 때문에 원문이 완전히 가려지지는 않음(남은 한계).
- 변경: `overlay/OverlayResult.kt` (BoxColor, 글자 그림자). 설정 · 의존성 변경 없음.

## ML Kit 번역 모델 미리 받기 (NA-12, #243)
- 배경: 실측(Note20, Wi-Fi 2.4GHz) 모델 받기 ko→en 27~34초(약 40MB), ko→ja 45~67초(영어 중간 모델 포함 약 79MB). 첫 번역 때 받으면 막히고, 60초 제한을 일본어가 넘겨 "네트워크" 실패가 됐다.
- (가) 언어를 정하면(원문 · 번역 언어 선택, 온보딩 시작) 그 쌍의 모델을 뒤에서 미리 받는다. `PrefetchModels` 유스케이스: 받은 언어는 건너뛰고, 영어가 끼지 않은 쌍은 영어도 받고, "Wi-Fi에서만 받기" 설정을 따르며, 실패해도 던지지 않는다.
- (나) 모델이 없는 채 번역이 시작되면 "언어 모델을 받는 중" 토스트(`MlKitTranslationEngine.onDownloadStart` → `TranslatorService`).
- (다) 받기 제한 60초 → 180초.
- 확인: analyze 0 · flutter test 241개 통과(`prefetch_models_test` 추가) · `MlKitTranslationEngineTest` 통과(2개 추가) · `flutter build apk --debug` 성공. 기기 확인 항목: 모델을 지운 상태에서 언어를 바꾸면 뒤에서 받아지고, 받는 도중 번역하면 안내가 뜬다. pubspec · Gradle · Manifest · Pigeon 변경 없음, 문자열 `model_downloading_notice`(ko/en) 추가.
- 참고: develop의 `GemmaModelManagerTest`가 `com.sun.net.httpserver`를 못 찾아 `:app:testDebugUnitTest` 전체 컴파일이 실패한다(이 작업과 무관, #241에서 Gemma가 제거되면 사라짐). 이번에는 그 파일만 잠시 빼고 `MlKitTranslationEngineTest`를 돌렸다.

## 디자인 캔버스 "깔끔 정리" 반영 (UI, #248)
- 규칙 보드(구조 · 모양 규칙)와 보드 CSS의 정리 블록을 기준으로 공통 컴포넌트부터 맞춤: 머리 · 탭바 선과 그림자 제거, 탭 고른 막대 제거, 행 묶음을 옅은 면(모서리 20)으로, 구역 제목 띠 제거, 입력 칸 옅은 면, 파스텔 타일을 옅은 한 색 + 회색 그림자로, 하단 고정 영역 그림자 제거.
- 화면: 홈(맨 위 빈 칸 28, 구역 제목 검정, 광고 자리 옅은 면), 기록(달력 · 목표 묶음 옅은 면, 칸 채움 색), 설정(제목 "설정" 추가), 단어장(구역 제목 검정, 외운 단어 작은 체크), 번역 기록(날짜 제목), 학습 시작(묶음), 입력 화면 좌우 20, 온보딩 목표 · 권한 행 여백.
- 네이티브 번역 결과 시트의 "번역 결과 N" 띠에서 바탕색 제거.
- 확인: `flutter analyze` 경고 0, `flutter test` 통과. 기기 화면 확인은 하지 않음(요청에 따라).
- 새로 그린 캔버스 화면 11개 대조 (코드 읽기로만, 코드가 기준이라 고치지 않음):
  - 구조 · 문구가 같음: 영역 고르기, 고정 영역, 덮기, 덮기 번역 중, 저장 완료, 기록 비어 있음.
  - 단어 카드: 캔버스는 번역 · 원래 문장을 옅은 상자 하나에 담고, 코드는 상자 없이 글만 두며 원래 문장이 기울임체.
  - 단어 추가 · 단어장 고르기: 캔버스는 흰 시트에 옅은 칸, 코드는 옅은 시트에 선 있는 흰 칸. 고른 단어장 표시는 캔버스가 체크 원, 코드는 초록 선.
  - 기본 제공 전체 보기: 캔버스는 단어장 4개와 초록 진행 막대, 코드는 아직 데이터가 없어 빈 화면이고 막대는 검정.
  - 단어장 비어 있음: "새 단어장" 버튼 높이가 캔버스 44, 코드 56. 기본 제공 자리도 코드는 빈 안내.
- 기기 확인(SM-N981N, 2026-12-24): 홈 · 단어장 · 기록 · 번역 기록 · 설정을 라이트 · 다크로, 번역 설정 · 언어를 라이트로 봄. 보고 고친 것: 진행 링이 선 굵기의 절반만큼 자리를 넘던 것(안쪽으로 그림), 기록 탭 번역 기록 "전체 보기"를 회색으로, 다크에서 머리 바탕만 밝게 뜨던 것을 화면 바탕색으로.
- 시험용 단어장으로 단어 목록 · 단어 카드 · 단어 추가 · 새 단어장 · 학습 시작 · 카드 · 테스트 · 짝 맞추기 · 떨어지는 단어 · 단어 조립 · 학습 결과를 라이트로 봄. 보고 고친 것:
  - 테스트 · 조립의 문제 영역과 학습 결과 영역: 화면 끝까지 닿던 띠를 모서리 24 카드(옅은 민트 / 옅은 노랑)로.
  - 새 단어장의 색 · 아이콘 줄이 이름 칸보다 안쪽(40)에 있던 것을 20으로. 테스트 시작 버튼 여백이 두 번 들어가던 것.
  - 뜻 묶음 안의 입력칸이 묶음 면과 같은 색이라 안 보이던 것을 흰 면으로 (`FieldGroupScope`).
  - 초록 버튼의 아이콘이 검게 나오던 것 (`AppButton`이 아이콘에 글자색을 넘김). "학습 범위" · "함정 조각" 글자를 회색으로.
  - 단어장 상세에서 외움 표시 · 빼기 · 옮기기 뒤 위쪽 "외운 단어 n / m"이 안 바뀌던 것 (디자인이 아닌 기존 동작 문제, 테스트 추가).
- 고친 뒤 기기에서 다시 보지 못한 것: 새 단어장, 학습 결과, 회색으로 바꾼 글자, 되돌리기 아이콘, 그리고 위 단어 · 학습 화면의 다크.
- 기기에서 못 본 것: 번역 결과 창과 오버레이.
- 남은 일: 위 차이를 어느 쪽에 맞출지 결정. 네이티브 오버레이 나머지 화면의 그림자 · 선은 이번에 손대지 않음.

## 기본 단어장 데이터 파일 (#209)
- `dist/wordbooks/`에 영어 종류별 5권(일상 · 회화 · 토익 · 비즈니스 · 학술) + ko/ja/zh 자주 쓰는 단어 + `index.json` 생성(en 3000 · 나머지 1000 표제어, 뜻 한 단어 여러 개). 생성 스크립트 `tools/starter_wordbook/`. pubspec 변경 없음. 앱 연결 · 내려받기은 아직 없음. 상세 [starter-wordbook.md](starter-wordbook.md), 결정 D-102.

## 기본 단어장 앱에 등록 (AD-24, #209)
- 영어 5권(일상 2,796 · 회화 719 · 토익 1,231 · 비즈니스 1,732 · 학술 950)에 한국어 뜻을 새로 써서 `dist/wordbooks/app/en-ko/`에 앱용 파일로 만들었다(`tools/starter_wordbook/build_app.py`).
- 앱: 단어장 화면 "기본 제공"에서 받기 → 단어장으로 저장 → 학습. Room 버전 7(`builtInId`), Pigeon `BuiltInWordbookHostApi`, 긴 목록용 `AppTileSliver`. 라이선스 화면에 출처 추가. 결정 D-103.
- 새 디자인(#248)을 합친 위에서 작업했다. pubspec · Gradle · Manifest 변경 없음.
- 확인: analyze 0, Flutter 테스트 · 네이티브 단위 테스트 통과, debug APK 빌드. 기기 확인 전: 실제 받기, v6 → v7 업데이트, 2,796개 저장 시간.
- 일본어 5권(일상 1,500 · JLPT N5·N4 1,299 · N3 2,072 · N2 1,603 · N1 2,616)도 같은 방식으로 등록. 한국어 뜻 7,590개를 새로 쓰고 읽기를 JMdict와 대조, 원 사이트 보관본에서 목록의 이용 조건(CC BY) 확인. 전체 보기는 언어별로 묶음.
- 중국어 3권(일상 2,001 · 뉴스 371 · 비즈니스 306)과 9개 언어 일상 단어장(스페인어 970 · 프랑스어 684 · 독일어 690 · 이탈리아어 685 · 포르투갈어 685 · 러시아어 690 · 베트남어 667 · 인도네시아어 669 · 태국어 664) 등록. 모두 12개 언어 22권.
- 남은 일: 기본 제공 단어도 검색되게 하기.

## 장면별 OCR · 표시 시험과 수정 (NA-09, #256)
- 시험 도구: `ScenarioBenchTest`(androidTest) — 게임 대사(이름표 + 대사, 라이트 · 다크, 세로 · 가로, 하단 안내), 표(일본어 · 중국어 · 한국어), 목록(작은 글자), 문단, 세로쓰기 19장면을 그려 읽히고 줄 정확도(95% 이상)와 블록 구조(같은 문단은 한 블록, 다른 항목은 다른 블록)를 본다. 환경: 에뮬레이터 Pixel_9 (1080×2424, 가로 2424×1080).
- 찾은 오류와 고친 것: (1) 일본어 · 중국어 표의 칸 · 목록 항목이 세로로 한 블록 → `OcrBlockMerger.splitLoose`(줄 간격이 넓고 문단처럼 이어지지 않으면 가름, 8자 미만 한중일 줄은 항목) (2) 대사 위 화자 이름이 대사와 한 블록 → `labelAbove` (3) ー↔一, 検索 · 入力 · パスワード 등 닮은꼴 → `OcrCjkFixes` (4) 영어 문장 첫머리 I가 「로 → 후처리 (5) 어두운 바탕의 짧은 줄이 구제에서 못 살아나던 것 → 색을 뒤집어 한 번 더 (6) 세로쓰기 줄 순서 → 오른쪽부터 (7) 결과 안내 띠가 아래쪽 번역을 덮음 → `OverlayHint`(아래 → 위 → 숨김).
- 수치: 장면 시험 12/18 통과 · 줄 정확 92.5% → 17/19 · 98.4% (구조 어긋남 3 → 0). 기존 합성 벤치 전체 과정 397/424 → 411/424, 글자 오류 1.0% → 0.4%, 누락 1 → 0.
- 남은 일: 상자 가장자리에 걸친 어두운 이름표 · 세로쓰기 글자 자체의 오인식(인식기 한계), 제목 + 설명 줄이 한 블록으로 묶이는 것(허용), 안내 띠 실제 화면 확인.

## 해상도 · 영상 캡처 환경 시험과 번역 점검 (NA-09, #258)
- `ScenarioBenchTest -e profiles base,small,tablet,lossy`: 같은 19장면을 기본(1080) · 작은 폰(720) · 태블릿(1620) · JPEG 55 영상 캡처로 읽혀 76장면. 처음 57장면(기본 제외) 46통과 · 줄 96.2% → 보정 뒤 76장면 65통과 · 줄 478/492(97.2%), 구조 어긋남 1장면(작은 폰 중국어 표 머리글).
- 찾은 오류: 일본어 히라가나 べ가 ベ로 읽힘(すべての → すベての) → 히라가나 사이의 ヘ · ベ · ペ를 히라가나로 (`OcrCjkFixes`).
- 못 고친 것(인식기 한계): 상자 가장자리에 걸친 어두운 이름표, 세로쓰기 글자 자체의 오인식, 작은 크기 표의 한 글자 오독(李→季).
- `TranslationBenchTest`: 한 · 일 · 중 · 영 · 독 · 서 25문장을 ML Kit 번역에 넣어 빈 결과 · 원문 반환 · 글자 잔류 · 속도를 본다. 25/25 통과. 모델이 있을 때 첫 번역 0.5~3.3초, 이후 평균 0.16초(최대 0.58초). 모델이 없을 때 첫 번역은 ja→ko 33초 · zh→ko 43초(영어 중간 모델 포함, 에뮬레이터 Wi-Fi) — 미리 받기(#243)로 줄임. 번역 문장 자체의 한계(田中太郎 → 타나카 타나로, 会社員 → 직원 등 짧은 낱말)는 ML Kit 한계라 고치지 못함.

- 최종 빌드 측정(에뮬레이터, 1회씩, 자동 · 전체 화면): 첫 표시 p50 1524→1304ms, 전체 완료 p50 2037→5151ms(누락 방지를 위해 인식기를 항상 3개 이상 실행, Q06), CER 0.45→0.33%, 묶기 F1 0.916→0.918. 독일어에서 언어 오판 증가(3.6→5.5%)와 중대 오류 1건. 폰 미확인.
- 실제 웹 문제 후속(에뮬레이터): 묶기 F1 자동 0.970 · 지정 0.972, MixedScreenTest 25/25, ScenarioBenchTest 65/76, JVM 412개 통과. nasa.gov 인식 56.2→10.8초(빌드당 1회). 전체 완료 시간은 처음 기준(2.2초)보다 느림(Q06). 폰 미확인.
