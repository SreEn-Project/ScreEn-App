/// [word] 뒤에 붙는 목적격 조사. 마지막 글자가 한글이 아니면 "을(를)".
String objectParticle(String word) {
  if (word.isEmpty) return '을(를)';
  final code = word.runes.last;
  if (code < 0xAC00 || code > 0xD7A3) return '을(를)';
  return (code - 0xAC00) % 28 == 0 ? '를' : '을';
}
