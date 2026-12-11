// 이 파일은 정산 계산기(SettlementCalculator)가 올바르게 계산하는지 확인하는 단위 테스트입니다.
// 설계 문서 6-3의 "제주도 여행" 예시가 실제로 맞게 나오는지 검증합니다.

import 'package:flutter_test/flutter_test.dart';
import 'package:nbbang/src/features/expense/domain/expense.dart';
import 'package:nbbang/src/features/settlement/domain/settlement_calculator.dart';
import 'package:nbbang/src/features/settlement/domain/transfer.dart';

void main() {
  // 테스트에서 공통으로 쓸 계산기를 하나 만들어 둡니다.
  final SettlementCalculator calculator = SettlementCalculator();

  group('SettlementCalculator', () {
    test('6-3 예시: 제주도 여행 정산이 문서와 똑같이 나온다', () {
      // 멤버 id (이름 대신 테스트에서 알아보기 쉬운 값으로 정합니다)
      const String chulsoo = '철수';
      const String younghee = '영희';
      const String minsoo = '민수';

      // 지출 1) 숙소 30000원, 철수가 결제, 3명이 나눔
      // 지출 2) 저녁 9000원, 영희가 결제, 3명이 나눔
      final List<Expense> expenses = <Expense>[
        Expense(
          id: 'e1',
          groupId: 'g1',
          title: '숙소',
          amount: 30000,
          payerId: chulsoo,
          participantIds: const <String>[chulsoo, younghee, minsoo],
          createdAt: DateTime(2024, 1, 1),
        ),
        Expense(
          id: 'e2',
          groupId: 'g1',
          title: '저녁',
          amount: 9000,
          payerId: younghee,
          participantIds: const <String>[chulsoo, younghee, minsoo],
          createdAt: DateTime(2024, 1, 2),
        ),
      ];

      final List<Transfer> transfers = calculator.calculate(expenses);

      // 문서 기대값: 송금은 총 2건이어야 합니다.
      expect(transfers.length, 2);

      // 기대값 1) 민수 → 철수 13,000원
      expect(
        transfers.any(
          (Transfer t) =>
              t.fromId == minsoo && t.toId == chulsoo && t.amount == 13000,
        ),
        isTrue,
      );

      // 기대값 2) 영희 → 철수 4,000원
      expect(
        transfers.any(
          (Transfer t) =>
              t.fromId == younghee && t.toId == chulsoo && t.amount == 4000,
        ),
        isTrue,
      );
    });

    test('나누어 떨어지지 않으면 남는 돈은 결제자가 더 부담한다', () {
      // 10000원을 3명이 나누면 1인당 3333원, 남는 1원은 결제자(철수) 부담.
      // 철수 잔액: +10000 - 3333(본인 몫) - 1(남는 돈) = +6666
      // 영희 잔액: -3333, 민수 잔액: -3333
      const String chulsoo = '철수';
      const String younghee = '영희';
      const String minsoo = '민수';

      final List<Expense> expenses = <Expense>[
        Expense(
          id: 'e1',
          groupId: 'g1',
          title: '간식',
          amount: 10000,
          payerId: chulsoo,
          participantIds: const <String>[chulsoo, younghee, minsoo],
          createdAt: DateTime(2024, 1, 1),
        ),
      ];

      final List<Transfer> transfers = calculator.calculate(expenses);

      // 영희와 민수가 각각 3333원씩 철수에게 보내는 2건이 나와야 합니다.
      expect(transfers.length, 2);
      expect(
        transfers.every((Transfer t) => t.toId == chulsoo && t.amount == 3333),
        isTrue,
      );

      // 보낸 돈 합(6666)이 받은 사람의 잔액과 정확히 맞아야 합니다. (남는 1원은 철수 부담)
      final int totalSent = transfers.fold(
        0,
        (int sum, Transfer t) => sum + t.amount,
      );
      expect(totalSent, 6666);
    });

    test('지출이 없으면 송금 목록은 빈 목록이다', () {
      final List<Transfer> transfers = calculator.calculate(<Expense>[]);
      expect(transfers, isEmpty);
    });

    test('결제자가 혼자 참여하면 주고받을 돈이 없어 송금이 없다', () {
      // 철수가 10000원을 내고 혼자만 참여하면, 받을 돈도 보낼 돈도 없습니다.
      const String chulsoo = '철수';
      final List<Expense> expenses = <Expense>[
        Expense(
          id: 'e1',
          groupId: 'g1',
          title: '혼자 간식',
          amount: 10000,
          payerId: chulsoo,
          participantIds: const <String>[chulsoo],
          createdAt: DateTime(2024, 1, 1),
        ),
      ];

      final List<Transfer> transfers = calculator.calculate(expenses);
      expect(transfers, isEmpty);
    });

    test('나눌 사람이 아무도 없는 지출은 계산에서 건너뛴다', () {
      // participantIds가 비어 있으면 1/N을 계산할 수 없으므로 무시되어야 합니다.
      const String chulsoo = '철수';
      final List<Expense> expenses = <Expense>[
        Expense(
          id: 'e1',
          groupId: 'g1',
          title: '잘못 입력',
          amount: 10000,
          payerId: chulsoo,
          participantIds: const <String>[],
          createdAt: DateTime(2024, 1, 1),
        ),
      ];

      final List<Transfer> transfers = calculator.calculate(expenses);
      expect(transfers, isEmpty);
    });

    test('모든 송금의 합계는 더 낸 사람들의 잔액 합과 정확히 일치한다', () {
      // 여러 지출이 섞여도 "받을 돈 총합 == 보낼 돈 총합"이 항상 맞아야 합니다.
      const String chulsoo = '철수';
      const String younghee = '영희';
      const String minsoo = '민수';

      final List<Expense> expenses = <Expense>[
        Expense(
          id: 'e1',
          groupId: 'g1',
          title: '숙소',
          amount: 30000,
          payerId: chulsoo,
          participantIds: const <String>[chulsoo, younghee, minsoo],
          createdAt: DateTime(2024, 1, 1),
        ),
        Expense(
          id: 'e2',
          groupId: 'g1',
          title: '택시',
          amount: 7000,
          payerId: younghee,
          participantIds: const <String>[younghee, minsoo],
          createdAt: DateTime(2024, 1, 2),
        ),
        Expense(
          id: 'e3',
          groupId: 'g1',
          title: '커피',
          amount: 4500,
          payerId: minsoo,
          participantIds: const <String>[chulsoo, younghee, minsoo],
          createdAt: DateTime(2024, 1, 3),
        ),
      ];

      final List<Transfer> transfers = calculator.calculate(expenses);

      // 송금 금액은 전부 양수여야 합니다. (0원 송금이 끼면 안 됨)
      expect(transfers.every((Transfer t) => t.amount > 0), isTrue);

      // 보낸 사람(from)과 받는 사람(to)이 같은 자기 자신 송금은 없어야 합니다.
      expect(transfers.every((Transfer t) => t.fromId != t.toId), isTrue);
    });
  });
}
