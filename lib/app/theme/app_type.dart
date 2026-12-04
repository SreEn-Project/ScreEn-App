/// 글자 크기 규격 (docs/design.md "글자 크기"). 시안 CSS의 크기를 단계로 묶었다.
/// 화면 · 컴포넌트는 숫자를 직접 쓰지 않고 이 이름을 쓴다. 읽어야 하는 글자는 [micro] 11 이상, [tiny]는 표시용.
abstract final class AppType {
  /// 시안에서 10px인 곳만: 광고 표시 · 틀린 횟수 배지 · 주간 칸 "오늘".
  static const double tiny = 10;

  /// 하단 탭 이름 · 작은 배지.
  static const double micro = 11;

  /// 구역 이름(초록 작은 제목) · 보조 설명.
  static const double caption = 12;

  /// 줄 아래 설명 · 발음.
  static const double body = 13;

  /// 단어장 줄 제목 · 검색칸.
  static const double bodyL = 14;

  /// 본문 · 입력칸 · 뜻.
  static const double title = 15;

  /// 단어 줄 · 큰 버튼.
  static const double titleL = 16;

  /// 상단 바 제목.
  static const double appBar = 17;

  /// 바로가기 타일 · 카드 제목.
  static const double tile = 18;

  /// 기본 제공 단어장 카드 제목.
  static const double featureTitle = 19;

  /// 시트 · 목록 큰 제목.
  static const double heading = 20;

  /// 화면 제목.
  static const double h1 = 24;

  /// 온보딩 제목.
  static const double headline = 28;

  /// 오늘의 단어.
  static const double display = 30;

  /// 결과 점수.
  static const double score = 38;

  /// 연속 일수.
  static const double hero = 44;
}
