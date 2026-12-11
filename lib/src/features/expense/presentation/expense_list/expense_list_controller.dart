// 이 파일은 "지출 목록"의 상태를 관리하는 Controller입니다.
// 저장소에서 특정 모임(groupId)의 지출을 불러오고, 추가/삭제한 뒤 화면을 새로 고칩니다.
// 모임마다 지출 목록이 다르므로, groupId를 생성자로 받는 "family" 형태로 만듭니다.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nbbang/src/features/expense/data/expense_providers.dart';
import 'package:nbbang/src/features/expense/domain/expense.dart';
import 'package:nbbang/src/features/expense/domain/expense_repository.dart';
import 'package:uuid/uuid.dart';

/// 특정 모임의 지출 목록 상태를 관리하는 Controller입니다.
///
/// 어느 모임의 지출인지는 생성자로 받은 groupId로 구분합니다.
class ExpenseListController extends AsyncNotifier<List<Expense>> {
  /// 이 Controller가 담당하는 모임의 id를 받아 만듭니다.
  ExpenseListController(this.groupId);

  /// 이 Controller가 다루는 모임의 id입니다.
  final String groupId;

  // 고유 id(겹치지 않는 번호)를 만들어 주는 도구입니다.
  final Uuid _uuid = const Uuid();

  @override
  Future<List<Expense>> build() async {
    // 화면을 처음 열 때, 이 모임(groupId)의 지출을 불러옵니다.
    final ExpenseRepository repository = ref.watch(expenseRepositoryProvider);
    return repository.fetchExpenses(groupId);
  }

  /// 새 지출을 추가합니다. id와 작성 시간은 자동으로 채웁니다.
  Future<void> addExpense({
    required String title,
    required int amount,
    required String payerId,
    required List<String> participantIds,
  }) async {
    final ExpenseRepository repository = ref.read(expenseRepositoryProvider);

    // 현재 모임(groupId)에 속한 새 지출을 만듭니다.
    final Expense newExpense = Expense(
      id: _uuid.v4(),
      groupId: groupId,
      title: title,
      amount: amount,
      payerId: payerId,
      participantIds: participantIds,
      createdAt: DateTime.now(),
    );

    await repository.addExpense(newExpense);
    await _reload();
  }

  /// 지출 1건을 삭제합니다.
  Future<void> deleteExpense(String expenseId) async {
    final ExpenseRepository repository = ref.read(expenseRepositoryProvider);
    await repository.deleteExpense(expenseId);
    await _reload();
  }

  /// 저장소에서 목록을 다시 읽어 와 상태를 갱신하는 내부 도우미입니다.
  Future<void> _reload() async {
    final ExpenseRepository repository = ref.read(expenseRepositoryProvider);
    // 현재 모임(groupId)의 지출 목록만 다시 불러옵니다.
    state = await AsyncValue.guard(() => repository.fetchExpenses(groupId));
  }
}

/// 지출 목록 Controller를 모임 id별로 꺼내 쓰도록 연결하는 Provider입니다.
///
/// 사용 예: ref.watch(expenseListControllerProvider(groupId))
final expenseListControllerProvider =
    AsyncNotifierProvider.family<ExpenseListController, List<Expense>, String>(
      ExpenseListController.new,
    );
