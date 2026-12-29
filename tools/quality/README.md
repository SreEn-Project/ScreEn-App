# 번역 품질 측정

직접 쓴 화면 자료를 앱의 번역 파이프라인에 넣고 정답과 견준다. 기준값은 [docs/quality-baseline.md](../../docs/quality-baseline.md).

| 파일 | 하는 일 |
|---|---|
| `corpus/tuning/<언어>.txt` | 조정용 화면 원고 56장 (영 · 일 · 간체 · 번체 각 8장, 나머지 6개 언어 각 4장) |
| `corpus/sweep.txt` | 앱이 원문으로 고를 수 있는 59개 언어 화면 1장씩 |
| `corpus/sentences.tsv` | ML Kit 번역 점검 문장. 언어당 20개 |
| `corpus/SHOTS.sha256` | 에뮬레이터 기준값을 낸 그림 · 정답 파일의 해시 |
| `baseline/emulator.json` · `phone-run0.json` | 에뮬레이터 기준 점수 / 폰 1회 점수(임시) |
| `build_corpus.py` | 원고 → HTML |
| `capture.py` | HTML을 에뮬레이터 Chrome에서 찍고 DOM 좌표로 정답을 만든다 |
| `run.sh` | 언어마다 프로세스를 나눠 재고 결과를 가져온다 |
| `unthrottle.ps1` | Windows가 가려진 에뮬레이터를 절전 속도로 돌리지 않게 한다. 시간을 재기 전에 실행 |
| `score.py` | 채점 · 기준값과 비교 (`test_score.py`는 채점기 점검) |
| `holdout.py` | 확인용 자료 봉인 · 확인 · 열기 |

그림(`shots/`), 결과(`out/`), 확인용 묶음(`holdout/holdout.zip`)은 저장소에 넣지 않는다. 조정용 · 언어 점검 · 확인용 모두 상태 표시줄과 주소창이 보이는 채로, 같은 포트(8765)로 찍는다. 글꼴이나 Chrome 판이 다르면 그림이 달라지므로, 기준값과 견줄 때는 `SHOTS.sha256`과 같은 그림을 쓴다. 다시 찍으면 시계 때문에 해시가 달라진다. 정답 JSON은 그대로여야 하고, 기준값은 새 그림으로 다시 잰다.

## 순서
```
pip install websockets pillow
python build_corpus.py corpus/tuning shots/html-tuning
python capture.py shots/html-tuning shots/tuning          # 에뮬레이터만. 실제 폰은 거절한다
(cd shots && sha256sum -c ../corpus/SHOTS.sha256)         # 갖고 있는 그림이 기준 그림인지

flutter build apk --debug
(cd ../../android && ./gradlew :app:assembleDebugAndroidTest)
adb -s <기기> install -r --user 0 <app-debug.apk>          # 테스트 APK도 같은 방법
X=/sdcard/Android/data/com.example.translation_poc_app/files/quality
adb -s <기기> push shots/tuning $X/
adb -s <기기> push shots/sweep corpus/sentences.tsv $X/

powershell -ExecutionPolicy Bypass -File unthrottle.ps1   # 에뮬레이터를 새로 띄울 때마다
./run.sh tuning new 5                                     # 1회에 10분쯤. out/new-0.jsonl ~ new-4.jsonl
./run.sh sweep new-sweep 1                                # 5분쯤

python score.py score out/new-?.jsonl shots/tuning -o out/new.json
python score.py compare baseline/emulator.json out/new.json   # 한도 넘게 나빠지면 종료 코드 1
python score.py sweep shots/sweep out/new-sweep-0.jsonl
```
개인 폰에서는 `connectedAndroidTest`(끝나면 앱을 지운다)와 `pm clear`를 쓰지 않는다.

시험 인자: `set`(tuning · sweep), `runs`, `only`(파일 이름 정규식), `modes`(auto,set), `out`, `download`(true면 언어 모델과 보조 인식 모델을 받는다. 기본 false), `file`(문장 파일). 문장은 `#sentences`.

## 같은 조건으로 재기
- **한 프로세스에서 10개 언어를 다 돌리지 않는다.** 앱이 연 번역 모델을 놓지 않아 RAM 4GB 에뮬레이터에서 1.2GB쯤에 꺼진다. `run.sh`가 언어마다 나눈다.
- **시간은 같은 자리에서 번갈아 잰 것끼리만 견준다.** 기준 빌드와 새 빌드를 A, B, A, B로 돌린다. 다른 때 잰 값은 PC 상태에 따라 크게 달라진다. 정확도 지표는 반복해도 같아 언제 재도 된다.
- 재는 동안 PC 덮개를 닫거나, 다른 세션이 같은 에뮬레이터를 쓰거나, 빌드를 돌리지 않는다.
- 기준값은 앱이 지원하는 언어의 번역 모델이 모두 받아진 상태다. 처음이면 `-e download true`로 6개 언어씩 받는다. 내려받기가 멈추면 `adb shell cmd jobscheduler run -f com.android.providers.downloads <작업 번호>`로 깨운다.

## 원고 형식
`== 이름 light|dark`로 화면을 시작하고 한 줄에 글 하나를 적는다. 칸은 `|`, 2단은 `||`로 나눈다.

`#` 제목 · `p` 문단 · `c` 가운데 문단 · `2` 2단 · `v` 세로쓰기 · `li` 목록(제목 | 설명) · `th` `tr` 표 · `me` `yo` 말풍선 · `say` 게임 대사(이름 | 대사) · `btn` 단추 · `card 색 제목 | 글` · `s` 11px 글 · `hint` 오른쪽 작은 글.
글 앞의 `*`는 부분 읽기에서 바뀌는 글이다. "바로 앞 화면"에는 같은 자리에 앞뒤를 바꾼 글이 있다.

## 지표
| 이름 | 정의 |
|---|---|
| CER | 줄마다 (편집 거리)의 합 ÷ 정답 글자 수. 띄어쓰기 · 전각 · 따옴표 모양은 보지 않는다 |
| 누락 줄 | 아무 글도 안 읽힌 정답 줄. 숫자 · 기호뿐인 칸은 앱이 일부러 버리므로 CER과 함께 세지 않는다 |
| 묶기 F1 | "같은 문단" 줄 쌍의 F1. 목록 제목과 그 설명은 묶여도 갈라져도 세지 않는다 |
| 잡음 줄 | 웹 영역 안에서 정답 줄과 30% 넘게 겹치지 않는 인식 줄 (한 번 도는 동안의 합) |
| 언어 틀림 | 글자가 2개 이상인 줄 중 판별 언어가 화면 언어와 다른 비율 |
| 번역 안 됨 | 번역 항목 중 실패 · 지원 안 함 |
| 중대 오류 | 빈 결과 · 원문 그대로 · 원문 글자 잔류 · 숫자/URL 손실 · 반복. 대답투와 끊김은 자동으로 못 가려 세지 않는다. 이름을 그대로 둔 것도 세므로 절댓값보다 변화를 본다 |
| 잘림 · 겹침 | 글이 막을 넘친 막 / 다른 막이나 번역 안 하는 글자를 덮은 막 |
| 작은 글자 · 크기 비 | 목표 크기의 0.8배 미만인 막 / 실제 ÷ 목표의 평균 |
| 시간 | 그림을 받은 뒤부터. `first`는 첫 번역이 나온 때. 캡처 시간은 들어 있지 않다 |

상태 표시줄 · 주소창 글은 채점하지 않지만 앱에는 그대로 들어간다. "나빠지지 않음"의 한도는 `score.py`의 `FLOOR`와 측정 오차 2배 중 큰 쪽이다. 시간은 "전체"의 p50만 보고, 적힌 값은 기준의 10%다.

막 계산은 앱의 `fitBox`를 부르지만, 그 앞 상자 준비는 `OverlayResult` 안에 있어 `OverlayProbe.kt`에 옮겨 적었다. `OverlayResult`를 바꾸면 같이 고친다.
