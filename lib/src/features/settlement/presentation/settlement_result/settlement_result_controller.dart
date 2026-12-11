// 이 파일은 "정산 결과"의 상태를 관리하는 Controller입니다.
// 저장소에서 특정 모임(groupId)의 지출을 불러온 뒤,
// SettlementCalculator로 송금 목록(Transfer)을 계산해 화면에 전달합니다.
// 모임마다 결과가 다르므로, groupId를 생성자로 받는 "family" 형태로 만듭니다.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nbbang/src/features/expense/data/expense_providers.dart';
import 'package:nbbang/src/features/expense/domain/expense.dart';
import 'package:nbbang/src/features/expense/domain/expense_repository.dart';
import 'package:nbbang/src/features/settlement/domain/settlement_calculator.dart';
import 'package:nbbang/src/features/settlement/domain/transfer.dart';

/// 특정 모임의 정산 결과(송금 목록) 상태를 관리하는 Controller입니다.
///
/// 어느 모임을 정산할지는 생성자로 받은 groupId로 구분합니다.
class SettlementResultController extends AsyncNotifier<List<Transfer>> {
  /// 이 Controller가 정산할 모임의 id를 받아 만듭니다.
  SettlementResultController(this.groupId);

  /// 이 Controller가 다루는 모임의 id입니다.
  final String groupId;

  // 실제 계산을 담당하는 순수 계산기입니다.
  final SettlementCalculator _calculator = SettlementCalculator();

  @override
  Future<List<Transfer>> build() async {
    // 이 모임(groupId)의 지출을 모두 불러옵니다.
    final ExpenseRepository repository = ref.watch(expenseRepositoryProvider);
    final List<Expense> expenses = await repository.fetchExpenses(groupId);

    // 불러온 지출로 송금 목록을 계산해 돌려줍니다.
    return _calculator.calculate(expenses);
  }
}

/// 정산 결과 Controller를 모임 id별로 꺼내 쓰도록 연결하는 Provider입니다.
///
/// 사용 예: ref.watch(settlementResultControllerProvider(groupId))
final settlementResultControllerProvider =
    AsyncNotifierProvider.family<
      SettlementResultController,
      List<Transfer>,
      String
    >(SettlementResultController.new);
