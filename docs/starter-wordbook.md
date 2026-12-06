# 기본(스타터) 단어장 데이터 (이슈 #209)

Wiktextract(kaikki.org)로 만든 **한 단어 · 여러 뜻** 데이터. 앱의 공유 단어 모델(단어 하나에 뜻 여러 개)과 같은 모양이다. 앱에 가져오는 화면 · 코드는 아직 없다(후속).

## 파일 (`dist/wordbooks/`, 앱에 넣지 않고 **내려받는** 파일 — 사용자 결정)
| 파일 | 표제어 | 뜻 | 크기 (JSON / gzip) |
|---|---|---|---|
| starter_en.json | 3000 | 11,361 | 1.3MB / 약 0.5MB |
| starter_ko.json | 1000 | 2,003 | 0.2MB |
| starter_ja.json | 1000 | 2,743 | 0.25MB |
| starter_zh.json | 1000 | 2,078 | 0.2MB |

합계 약 2MB. 앱에 묶지 않는다(assets 아님). 정적 호스팅(GitHub Releases 등)에 올리고 앱이 `index.json`(버전 · 크기 · sha256)을 읽어 필요한 언어만 받는다. 서버(SV-)는 계정 · 동기화가 필요해질 때 정한다. 내려받는 코드는 후속.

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
- 빈도 순위는 wordfreq(Apache-2.0 코드, 데이터 CC BY-SA 4.0)로 매겼고 순위 숫자만 담았다.

## 다시 만들기
[tools/starter_wordbook/README.md](../tools/starter_wordbook/README.md). 원본: enwiktionary 덤프 2026-10-01 (kaikki.org 추출 2026-10-30).
