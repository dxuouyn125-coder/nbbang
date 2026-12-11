// 이 파일은 금액 포맷터(formatWon)가 숫자를 보기 좋은 글자로 바꾸는지 확인하는 단위 테스트입니다.
// 세 자리마다 쉼표가 제대로 들어가는지, 0/음수/큰 금액 같은 경계값도 함께 검증합니다.

import 'package:flutter_test/flutter_test.dart';
import 'package:nbbang/src/core/utils/money_formatter.dart';

void main() {
  group('formatWon', () {
    test('세 자리마다 쉼표를 찍고 "원"을 붙인다', () {
      expect(formatWon(10000), '10,000원');
      expect(formatWon(1234567), '1,234,567원');
    });

    test('천 미만 금액은 쉼표 없이 그대로 표시한다', () {
      expect(formatWon(0), '0원');
      expect(formatWon(1), '1원');
      expect(formatWon(999), '999원');
    });

    test('정확히 1,000원은 쉼표가 한 개 들어간다', () {
      expect(formatWon(1000), '1,000원');
    });

    test('음수 금액은 앞에 마이너스 기호를 붙인다', () {
      expect(formatWon(-3333), '-3,333원');
      expect(formatWon(-1000000), '-1,000,000원');
    });
  });
}
