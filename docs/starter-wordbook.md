# 기본(스타터) 단어장 데이터 (이슈 #209)

Wiktextract(kaikki.org)로 만든 **한 단어 · 여러 뜻** 데이터. 앱의 공유 단어 모델(단어 하나에 뜻 여러 개)과 같은 모양이다. 앱에 가져오는 화면 · 코드는 아직 없다(후속).

## 파일 (`dist/wordbooks/`, 앱에 넣지 않고 **내려받는** 파일 — 사용자 결정)
단계(기초/일반)가 아니라 **종류별**로 나눈다(사용자 결정). 종류마다 파일 하나, `index.json`이 목록(언어 · id · 이름 · 설명 · 단어 수 · 크기 · sha256, schema 3).

| 언어 | 단어장 | 단어 수 | 크기 |
|---|---|---|---|
| en | daily 일상 영어 (NGSL 1.2) | 2,796 | 1.4MB |
| en | spoken 회화 영어 (NGSL-Spoken) | 719 | 0.4MB |
| en | toeic 토익 영어 (TSL 1.2) | 1,231 | 0.5MB |
| en | business 비즈니스 영어 (BSL 1.2) | 1,732 | 0.7MB |
| en | academic 학술 영어 (NAWL 1.2) | 950 | 0.4MB |
| ko · ja · zh | common 자주 쓰는 단어 (wordfreq 빈도 상위) | 각 1,000 | 0.2~0.25MB |

- 영어 종류는 Browne · Culligan · Phillips의 공개 단어 목록(newgeneralservicelist.com, CC BY-SA 4.0)으로 정하고 뜻 · 예문은 Wiktextract에서 붙였다. 목록 단어의 99% 이상에 뜻이 있다.
- Wiktextract에는 토익 · HSK · TOPIK 표시가 없고(JLPT는 20개 안팎) 주제 분류는 단어가 적다(의학 1.1만 · 컴퓨터 8천 · 금융 2.5천 · 비즈니스 1.8천 · 음식/여행 약 300). 그래서 종류는 외부 공개 목록으로 정한다. 다른 언어의 시험 · 주제별은 목록의 라이선스를 확인한 뒤 더한다.
- 앱에 묶지 않는다(assets 아님). 정적 호스팅(GitHub Releases 등)에 올리고 앱이 `index.json`을 읽어 필요한 단어장만 받는다. 서버(SV-)는 계정 · 동기화가 필요해질 때 정한다. 내려받는 코드는 후속.

## 모양
```
{schema, language, glossLanguage:"en", source, license, licenseUrl, frequencySource, count,
 words:[{ w:표제어, n:빈도순위,
          e:[{ p:품사, i:IPA(영어만), r:로마자/병음, k:가나(일본어),
               s:[{ g:뜻(영어), x:예문, xt:예문 번역(영어), ko:[한국어 번역…] }] }] }]}
```
- 표제어는 wordfreq 빈도순(`n`). Wiktionary에 항목이 없거나 활용형 · 이형 · 접사 · 고유명 · 기호뿐인 것은 건너뛰고 목표 수까지 채웠다.
- 품사 최대 3개(영어 2개), 품사당 뜻 최대 3개. 옛말 · 드문 말 · 비속어 · 활용형 뜻은 뺐다.
- 예문은 Wiktextract 자체 예문만(Tatoeba 안 씀). 한 · 일 · 중 예문은 영어 번역이 있는 것만 담았다.
- 한국어: 뜻(`g`)은 **영어**다. 영어 표제어에서만 Wiktionary의 한국어 번역(`ko`)이 일부 붙는다(3000개 중 약 20%). 나머지 한국어 뜻은 앱이 번역(ML Kit 등)으로 채워야 한다 — 열린 결정.
- 한국어 표제어는 어간 대신 사전형(`-다`)을 쓴다.

## 라이선스 · 출처 표기 (CC BY-SA 4.0)
- 내용은 Wiktionary 기여자들의 글이며 **CC BY-SA 4.0**이다. 이 데이터 파일(가공본)도 같은 조건(**동일 조건 변경 허락**)으로 배포해야 한다. 앱 코드는 별개 저작물이므로 이 조건을 받지 않는다 — 단, 데이터를 코드에 섞어 넣지 말고 별도 파일로 둔다(지금 구조).
- 요구 사항: 출처 · 라이선스 링크 · **변경 사실**(가공: 선별 · 축약) 표기. 각 JSON의 `source` · `license` 필드에 담았다.
- 앱 안 표기(후속 화면 작업): 설정 > 앱 정보에 "기본 단어장: Wiktionary 기여자 · Wiktextract(Tatu Ylonen) · kaikki.org, CC BY-SA 4.0, 선별 · 축약함"과 라이선스 링크. 사용자가 담은 단어는 사용자 데이터이므로 공유 조건 대상이 아니다.
- 영어 종류별 단어 목록(NGSL · NGSL-Spoken · TSL · BSL · NAWL)은 Browne, Culligan, Phillips 저, CC BY-SA 4.0 — 앱 정보에 같이 적는다.
- 빈도 순위는 wordfreq(Apache-2.0 코드, 데이터 CC BY-SA 4.0)로 매겼고 순위 숫자만 담았다.

## 다시 만들기
[tools/starter_wordbook/README.md](../tools/starter_wordbook/README.md). 원본: enwiktionary 덤프 2026-10-01 (kaikki.org 추출 2026-10-30).
