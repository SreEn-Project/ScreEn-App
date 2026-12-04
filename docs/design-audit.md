# 디자인 시안 대조표 (redesign/188-overall)

시안 캔버스 "ScreEn 와이어프레임"의 보드 90장을 화면별로 보드 요소와 앱을 대조한 결과 (2026-12-03).
기능만 없는 모양은 [ui-only.md](ui-only.md)에 따로 정리한다.

**확인 방법** — Flutter 화면: 헤드리스 스크린샷(`flutter test --run-skipped -t screenshot test/screenshots`)을 시안 보드 이미지와 나란히 비교.
네이티브 오버레이(Overlay* · Float*): 보드 HTML/CSS 값과 Compose 코드를 대조하고 빌드 · 단위 테스트만 했다. **기기 화면 확인은 아직**이다.

## 홈
| 보드 | 대조한 요소 | 결과 · 남은 차이 |
|---|---|---|
| Main · HomeScroll | 학습 기록(연속 일수 · 링 · 주간 칸) · 광고 · 오늘의 단어(가로 넘김 · 아이콘 버튼 2) · 바로가기 · 모르는 단어 | 일치. 광고는 빈 자리. 링은 외운 단어 수. "주 고르기" 시트는 보드가 없어 기록 달력을 재사용(D-080) |
| HomeBubble | 번역 버튼 버블 2개 · 막 | 일치 (번역 설정 → 번역 설정 화면) |

## 단어장
| 보드 | 대조한 요소 | 결과 · 남은 차이 |
|---|---|---|
| Wordbooks · WordbooksScroll | 검색 칸 · 전체 단어 · 기본 제공 · 내 단어장 "전체 보기" · "N단어" · 광고 | 일치. 기본 제공은 빈 화면, 광고는 빈 자리 |
| WordbookSearch | 검색창이 상단 바 · 최근 검색 · 언어 격자 | 일치 |
| WordListAll · WordListSearch | 단어장별 묶음, 검색 결과 두 묶음 | 일치 |
| WordListMine | 내 단어장 전체 목록 | 일치 |
| WordbookDetail · DetailWord · DetailMeaning · WordbookView | 요약(링) · "단어 N" 띠 · 가리기 · 아래 버튼 | 아래 버튼은 화면 아래 고정 (시안은 목록 끝). 띠 위에 정렬 · 보기 방식 칩(D-082 · D-086, 보드에도 반영). "테스트 보기"는 이 단어장을 고른 학습 시작을 연다(D-084, 보드에 이동 대상 표시 없음) |
| WordbookMenu · WordRowMenu · WordbookDelete | ⋮ 팝업 · 삭제 확인창 | 단어장 ⋮ 메뉴는 편집 · 삭제만(D-082, 보드에는 정렬 · 보기 방식이 남아 있음) |
| WordbookNew · WordbookEdit | 이름 · 색 · 아이콘 · 언어 · 하단 버튼 | 일치 |
| WordDetail · WordEdit | 상세 카드 · 편집 화면 | 상세 일치. 수정은 단어 정보 → 단어장 → 뜻(뜻마다 예문) 순서, 단어장은 내 단어장 목록에서 고름(D-081 · D-089). WordEdit 보드는 예전 순서 · 예문 한 칸 |
| SheetWordSort | 설명 · 정렬 5줄 · 동그란 표시 | 일치. 설정 화면에서만 연다(D-082) |

## 학습
| 보드 | 대조한 요소 | 결과 · 남은 차이 |
|---|---|---|
| LearnStart · LearnPick | 단어장 선택 · 학습 방식 타일 · 선택 시트 | 일치. 학습 방식의 설정 화면(테스트 · 떨어지는 단어 · 조립)은 보드가 없지만 남김 |
| Cards · CardFront · CardBack | 카드 앞 · 뒤 · 아래 버튼 | 일치. 모르는 카드가 없으면 "처음부터 다시" |
| TestType · Result | 입력형 · 결과 | 일치 |
| GameMatch | 안내 띠 · 점수 · 곡선 잇기 · 광고 | 맞힌 짝은 새 단어로 바뀜. 광고는 빈 자리 |
| GameFalling | 점수 · 하트 · 콤보 · 블록 · 바닥 · 입력 | 일치. 시계는 지난 시간 |
| GameAssemble | 문제 띠 · 칸 · 조각 · 되돌리기 · 확인 | 일치 |

## 기록 · 학습 목표
| 보드 | 대조한 요소 | 결과 · 남은 차이 |
|---|---|---|
| History · HistoryScroll | 달력 · 고른 날 목표 · 광고 · 번역 기록 미리보기 | 직접 만든 목표의 × 없음(설정 화면에서 삭제) |
| HistoryAll | 날짜 접기 · 밀어서 삭제 · 저장 일시정지 · 전체 삭제 | 시안에 없는 검색 · 기간 칩은 뺐다 |
| StudyGoal · StudyGoalScroll | 달력 선택 · 그 날 목표 · 자동 · 직접 | 일치 |
| GoalWord · GoalCount · GoalTime · GoalAuto | 목표치 시트 · 휠 · 추가 시트 | 일치 |

## 설정 · AI
| 보드 | 대조한 요소 | 결과 · 남은 차이 |
|---|---|---|
| Settings · SettingsScroll | 묶음 · 줄 값 | 일치. 알림 · 백업 일부는 모양만. 기타에 문의하기 줄(D-085) |
| Contact · ContactFilled | 종류 · 내용 · 함께 보내기 · 아래 단추 | 받는 주소는 `contactEmail`. 앱은 붙인 사진을 미리보기 타일과 "n/3"으로 보인다 — ContactFilled 보드는 아직 "1장" 글자만(타일 없음). 답장 이메일 칸 · 서버 전송 안내 · "보내기" · 보내는 중 표시도 보드에 없다(D-094) |
| TranslateSettings · Scroll | 언어 카드 · 엔진 · 캡처 · 표시 · 자동 번역 | 모양 일치. 보드는 표시가 "목록" · 캡처가 "드래그"인데 자동 번역 · 닫기 줄이 켤 수 있는 모습 — 앱은 흐리게 + 안내(D-092) |
| SheetCapture · SheetDisplay · SheetShowDelay · SheetCloseDelay | 제목 · 항목 · 설명 · 고른 줄 | 일치 (뒤 배경의 언어 줄은 TranslateSettings 보드를 따름) |
| SheetSize · SheetOpacity | 버튼 미리보기 · 값 · 슬라이더 · 확인 | 일치 |
| LangSettings · Add · To · From · Fold · Scroll · SettingsLangFrom · SettingsLangTo | 언어 선택 · 모델 · 빠른 언어 | ML Kit은 받는 비율 · 중간 취소 없음, 크기 30MB 고정 |
| EnginePick · ExtKeys · ExtKeyInput · DialogKeyDelete | 우선순위 · 키 · 시트 · 삭제 확인 | ExtKeys에 시안에 없는 "고급 설정"이 남음(결정 필요). 키 시트에 전송 안내 문장. EnginePick은 ML Kit도 순서에 넣고 AI 스위치 · 준비 전 흐림 추가(D-083, 보드는 ML Kit이 "마지막 대체"로 고정) |
| AiModel · AiModelLoading · AiModelReady | 받기 전 · 중 · 후 | 버전 · 크기 고정 표시. 토큰 칸은 막혔을 때만 |
| CacheClear · Backup · AppInfo | 캐시 · 백업 · 앱 정보 | 모양만인 항목은 ui-only.md |

## 온보딩 · 권한
| 보드 | 대조한 요소 | 결과 · 남은 차이 |
|---|---|---|
| Onboarding · 2 · 3 · 4 | 그림 · 제목 · 점 · 뒤로/건너뛰기 | 일치 |
| OnboardLang | 원문 · 번역 카드 · 언어 목록 | 목록은 모든 언어(한 · 영 · 일 · 중 · 스페인어 먼저) |
| OnboardPerm | 권한 3줄 · 안내 · 건너뛰기 | 필수는 "다른 앱 위에 표시"만 |
| OnboardGoal | 자동 목표 · 추천 · 나중에 | 일치 |

## 오버레이 (네이티브) — 기기 확인 전
| 보드 | 대조한 요소 | 결과 · 남은 차이 |
|---|---|---|
| Overlay | 언어 알약 · 전체 복사 · × · "번역 결과 N" 띠 · 고름 원 줄 · 단어 저장 · 다시 번역 | 맞춤. 한 줄만 고름. 원문 단어를 누르면 사전 카드(시안에 없는 동작). 건너뛴 글 수 안내가 있을 때 한 줄 추가 |
| OverlayPara | 문단 한 줄 | 맞춤. "단어 저장"은 문단 전체 |
| OverlayErrBlocked · Network · NoModel · NoText | 떠 있는 안내 카드 | 맞춤 |
| FloatBtn | 대기 · 번역 중 · 자동 · 끄기 · 닫기 영역 | 맞춤 |
| FloatMenu · FloatCapture · FloatLang · FloatSetting | 버블 4 · 선택 카드 · 언어 카드 · 설정 줄(이름 + 값) | 맞춤 |

## 규칙 보드
| 보드 | 반영 위치 |
|---|---|
| Style · StyleDark · StylePastel | design.md 색 · 파스텔 · 수치 표, `lib/app/theme/`, 네이티브 `colors.xml` |
| StyleFeedback | `AppToast` · `AppNotice` · `showAppConfirm` · 로딩 컴포넌트 |
