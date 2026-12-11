// 이 파일은 금액(int, 원 단위)을 사람이 보기 좋은 글자로 바꿔 주는 도구입니다.
// 예: 10000 -> "10,000원"

/// 금액을 세 자리마다 쉼표를 찍어 "원"을 붙인 문자열로 바꿉니다.
///
/// 예시: formatWon(10000) == "10,000원"
String formatWon(int amount) {
  // 숫자를 글자로 바꾼 뒤, 뒤에서부터 3자리마다 쉼표를 넣습니다.
  final String digits = amount.abs().toString();
  final StringBuffer buffer = StringBuffer();

  for (int i = 0; i < digits.length; i++) {
    // 앞에서부터 글자를 넣되, 남은 글자 수가 3의 배수가 되는 자리에 쉼표를 찍습니다.
    final int remaining = digits.length - i;
    buffer.write(digits[i]);
    if (remaining > 1 && remaining % 3 == 1) {
      buffer.write(',');
    }
  }

  // 음수라면 앞에 마이너스 기호를 붙입니다.
  final String sign = amount < 0 ? '-' : '';
  return '$sign${buffer.toString()}원';
}
