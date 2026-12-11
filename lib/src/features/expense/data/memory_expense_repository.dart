// 이 파일은 지출을 "앱 메모리(List)"에 저장하는 저장소입니다.
// 개발 초기 단계에서 Firebase 없이 먼저 동작을 확인하려고 만듭니다.
// 주의: 앱을 껐다 켜면 데이터가 사라집니다.

import 'package:nbbang/src/features/expense/domain/expense.dart';
import 'package:nbbang/src/features/expense/domain/expense_repository.dart';

/// 지출을 메모리(List) 안에 저장하는 저장소입니다.
class MemoryExpenseRepository implements ExpenseRepository {
  // 모든 모임의 지출들을 하나의 목록에 담아 둡니다. (groupId로 구분)
  final List<Expense> _expenses = <Expense>[];

  @override
  Future<List<Expense>> fetchExpenses(String groupId) async {
    // 요청한 모임(groupId)에 속한 지출만 골라서 돌려줍니다.
    return _expenses
        .where((Expense expense) => expense.groupId == groupId)
        .toList(growable: false);
  }

  @override
  Future<void> addExpense(Expense expense) async {
    _expenses.add(expense);
  }

  @override
  Future<void> deleteExpense(String expenseId) async {
    // id가 일치하는 지출을 목록에서 제거합니다.
    _expenses.removeWhere((Expense expense) => expense.id == expenseId);
  }
}
