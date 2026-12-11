// 이 파일은 "지출 저장소가 반드시 지켜야 할 약속(규칙)"을 정한 추상 클래스입니다.
// 실제 저장 방식(메모리/Firebase)은 여기서 정하지 않고 기능 목록만 정합니다.

import 'package:nbbang/src/features/expense/domain/expense.dart';

/// 지출(Expense) 데이터를 저장하고 꺼내 오는 저장소의 약속입니다.
abstract class ExpenseRepository {
  /// 특정 모임(groupId)에 속한 지출 목록을 가져옵니다.
  Future<List<Expense>> fetchExpenses(String groupId);

  /// 지출 1건을 새로 추가합니다.
  Future<void> addExpense(Expense expense);

  /// 지출 1건을 id로 찾아 삭제합니다.
  Future<void> deleteExpense(String expenseId);
}
