/// [word] 뒤에 붙는 목적격 조사. 마지막 글자가 한글이 아니면 "을(를)".
String objectParticle(String word) {
  if (word.isEmpty) return '을(를)';
  final code = word.runes.last;
  if (code < 0xAC00 || code > 0xD7A3) return '을(를)';
  return (code - 0xAC00) % 28 == 0 ? '를' : '을';
}

/// 낱말 뒤에 붙는 방향 조사: "카드로" · "단어 조립으로". 받침이 없거나 ㄹ이면 "로".
String directionParticle(String word) {
  if (word.isEmpty) return '로';
  final code = word.runes.last - 0xAC00;
  if (code < 0 || code > 11171) return '(으)로';
  final tail = code % 28;
  return tail == 0 || tail == 8 ? '로' : '으로';
}
