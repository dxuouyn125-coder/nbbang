// 이 파일은 지출을 "Firebase Cloud Firestore(서버)"에 저장하는 저장소입니다.
// 메모리 저장소와 달리, 앱을 껐다 켜도 데이터가 사라지지 않습니다.
// ExpenseRepository 약속을 똑같이 지키므로, Provider의 한 줄만 바꾸면 교체됩니다.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nbbang/src/features/expense/domain/expense.dart';
import 'package:nbbang/src/features/expense/domain/expense_repository.dart';

/// 지출을 Firestore의 'expenses' 컬렉션에 저장하는 저장소입니다.
///
/// 각 지출은 Expense.id를 문서 이름으로 사용하며, groupId로 모임을 구분합니다.
class FirestoreExpenseRepository implements ExpenseRepository {
  // 'expenses' 컬렉션을 가리키는 참조입니다. (지출 문서들이 모여 있는 곳)
  final CollectionReference<Map<String, dynamic>> _collection =
      FirebaseFirestore.instance.collection('expenses');

  @override
  Future<List<Expense>> fetchExpenses(String groupId) async {
    // groupId가 일치하는 지출 문서만 골라서 읽어 옵니다.
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _collection
        .where('groupId', isEqualTo: groupId)
        .get();

    // 각 문서의 데이터(Map)를 Expense 객체로 바꿔서 목록으로 만듭니다.
    return snapshot.docs
        .map(
          (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
              Expense.fromJson(doc.data()),
        )
        .toList(growable: false);
  }

  @override
  Future<void> addExpense(Expense expense) async {
    // 지출 id를 문서 이름으로 삼아 저장합니다. (같은 id면 덮어쓰기)
    await _collection.doc(expense.id).set(expense.toJson());
  }

  @override
  Future<void> deleteExpense(String expenseId) async {
    // id와 같은 이름의 문서를 찾아 삭제합니다.
    await _collection.doc(expenseId).delete();
  }
}
