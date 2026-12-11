// 이 파일은 정산의 "핵심 계산 알고리즘"입니다.
// 지출 목록을 받아서, "누가 누구에게 얼마를 보내면 되는지"(송금 목록)를
// 송금 횟수가 가장 적게 되도록 계산해 줍니다.
// 금액은 모두 int(원 단위)이며, 나누어 떨어지지 않는 1원은 결제자가 더 부담합니다.

import 'package:nbbang/src/features/expense/domain/expense.dart';
import 'package:nbbang/src/features/settlement/domain/transfer.dart';

/// 지출 목록을 받아 최소 송금 목록(정산 결과)을 계산하는 도구입니다.
///
/// 저장소나 화면과 상관없는 "순수한 계산기"이므로, 단위 테스트하기 쉽습니다.
class SettlementCalculator {
  /// 지출 목록(expenses)으로 정산 송금 목록을 계산해 돌려줍니다.
  ///
  /// 계산 순서:
  /// 1) 각 사람의 잔액(balance = 낸 돈 − 내야 할 돈)을 구한다.
  /// 2) 남는 1원은 결제자가 더 부담하도록 몫을 나눈다.
  /// 3) 받을 사람과 보낼 사람을 큰 금액끼리 짝지어 송금 횟수를 최소화한다.
  List<Transfer> calculate(List<Expense> expenses) {
    // 1) 멤버별 잔액(balance)을 모으는 지도(map)입니다.
    //    key = 멤버 id, value = 잔액(+면 받을 돈, -면 보낼 돈)
    final Map<String, int> balances = <String, int>{};

    // 잔액 지도에 값을 더해 주는 작은 도우미입니다. (처음 나오는 멤버는 0에서 시작)
    void addBalance(String memberId, int amount) {
      balances[memberId] = (balances[memberId] ?? 0) + amount;
    }

    // 2) 지출을 하나씩 돌면서 "낸 돈"과 "내야 할 돈"을 잔액에 반영합니다.
    for (final Expense expense in expenses) {
      // 나눌 사람이 없으면 계산할 수 없으므로 이 지출은 건너뜁니다.
      final int participantCount = expense.participantIds.length;
      if (participantCount == 0) {
        continue;
      }

      // 결제자는 전체 금액을 "냈다"고 기록합니다. (+)
      addBalance(expense.payerId, expense.amount);

      // 1인당 기본 부담액(버림)과, 나누고 남는 돈을 구합니다.
      final int share = expense.amount ~/ participantCount;
      final int remainder = expense.amount % participantCount;

      // 나눌 사람들은 각자 기본 부담액만큼 "내야 한다"고 기록합니다. (-)
      for (final String participantId in expense.participantIds) {
        addBalance(participantId, -share);
      }

      // 남는 1원들은 결제자가 더 부담합니다. (결제자 잔액에서 추가로 빼기)
      if (remainder != 0) {
        addBalance(expense.payerId, -remainder);
      }
    }

    // 3) 잔액을 "받을 사람(+)"과 "보낼 사람(-)" 두 묶음으로 나눕니다.
    //    잔액이 0인 사람은 주고받을 게 없으므로 제외합니다.
    final List<_Balance> creditors = <_Balance>[]; // 받을 사람들
    final List<_Balance> debtors = <_Balance>[]; // 보낼 사람들

    balances.forEach((String memberId, int balance) {
      if (balance > 0) {
        creditors.add(_Balance(memberId, balance));
      } else if (balance < 0) {
        // 보낼 사람은 금액을 양수로 바꿔서 다루면 계산이 편합니다.
        debtors.add(_Balance(memberId, -balance));
      }
    });

    // 금액이 큰 사람부터 짝지으려고 내림차순으로 정렬합니다.
    creditors.sort((_Balance a, _Balance b) => b.amount.compareTo(a.amount));
    debtors.sort((_Balance a, _Balance b) => b.amount.compareTo(a.amount));

    // 4) 큰 금액끼리 짝지으며 송금 목록을 만듭니다.
    final List<Transfer> transfers = <Transfer>[];
    int creditorIndex = 0;
    int debtorIndex = 0;

    while (creditorIndex < creditors.length && debtorIndex < debtors.length) {
      final _Balance creditor = creditors[creditorIndex];
      final _Balance debtor = debtors[debtorIndex];

      // 둘 중 더 작은 금액만큼만 송금합니다.
      final int amount = creditor.amount < debtor.amount
          ? creditor.amount
          : debtor.amount;

      // 보낼 사람 -> 받을 사람 으로 amount만큼 송금 기록을 추가합니다.
      transfers.add(
        Transfer(
          fromId: debtor.memberId,
          toId: creditor.memberId,
          amount: amount,
        ),
      );

      // 송금한 만큼 두 사람의 남은 금액을 줄입니다.
      creditor.amount -= amount;
      debtor.amount -= amount;

      // 남은 금액이 0이 된 사람은 다음 사람으로 넘어갑니다.
      if (creditor.amount == 0) {
        creditorIndex++;
      }
      if (debtor.amount == 0) {
        debtorIndex++;
      }
    }

    return transfers;
  }
}

/// 계산 중에만 쓰는 "멤버 1명의 잔액" 묶음입니다. (이 파일 안에서만 사용)
///
/// amount 값을 계산하며 바꿔야 하므로 final이 아닌 변수로 둡니다.
class _Balance {
  /// 멤버 id와 잔액(양수)을 받아 만듭니다.
  _Balance(this.memberId, this.amount);

  /// 멤버 고유 id입니다.
  final String memberId;

  /// 아직 주고받아야 할 남은 금액입니다. (계산하며 줄어듭니다)
  int amount;
}
