// 이 파일은 지출 저장소를 앱 곳곳에서 꺼내 쓸 수 있도록 Riverpod Provider로 연결합니다.
// 지금은 "Firebase(Firestore) 저장소"를 쓰도록 연결해 두었습니다.
// 메모리 저장소로 되돌리고 싶으면, 아래 return 한 줄만 MemoryExpenseRepository로 바꾸면 됩니다.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nbbang/src/features/expense/data/firestore_expense_repository.dart';
import 'package:nbbang/src/features/expense/domain/expense_repository.dart';

/// 앱 전체에서 사용할 지출 저장소를 제공하는 Provider입니다.
///
/// 지금은 FirestoreExpenseRepository(Firebase 서버 저장소)를 돌려줍니다.
final Provider<ExpenseRepository> expenseRepositoryProvider =
    Provider<ExpenseRepository>((Ref ref) {
      return FirestoreExpenseRepository();
    });
