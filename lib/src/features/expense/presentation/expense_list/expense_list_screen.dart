// 이 파일은 "지출 목록" 화면입니다.
// 특정 모임(groupId)의 지출 내역을 리스트로 보여 주고, 맨 위에 총액을 표시합니다.
// + 버튼을 누르면 새 지출을 입력하는 화면으로 이동합니다.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nbbang/src/core/utils/money_formatter.dart';
import 'package:nbbang/src/features/expense/domain/expense.dart';
import 'package:nbbang/src/features/expense/presentation/expense_list/expense_list_controller.dart';
import 'package:nbbang/src/features/member/domain/member.dart';
import 'package:nbbang/src/features/member/presentation/member_list/member_list_controller.dart';

/// 특정 모임의 지출 목록과 총액을 보여 주는 화면입니다.
///
/// 어느 모임인지 구분하기 위해 groupId를 받습니다.
class ExpenseListScreen extends ConsumerWidget {
  /// 지출 목록 화면을 만듭니다.
  const ExpenseListScreen({required this.groupId, super.key});

  /// 이 화면이 보여 줄 모임의 id입니다.
  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 이 모임(groupId)의 지출 목록 상태를 지켜봅니다.
    final AsyncValue<List<Expense>> expensesState = ref.watch(
      expenseListControllerProvider(groupId),
    );

    // 결제자 이름을 화면에 보여 주려면 멤버 목록도 함께 필요합니다.
    final AsyncValue<List<Member>> membersState = ref.watch(
      memberListControllerProvider(groupId),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('지출 목록'),
        actions: <Widget>[
          // 정산하기 버튼: 정산 결과 화면으로 이동합니다.
          IconButton(
            icon: const Icon(Icons.calculate_outlined),
            tooltip: '정산하기',
            onPressed: () => context.goNamed(
              'settlement',
              pathParameters: <String, String>{'groupId': groupId},
            ),
          ),
        ],
      ),
      body: expensesState.when(
        // 불러오는 중: 가운데 빙글빙글 도는 표시
        loading: () => const Center(child: CircularProgressIndicator()),
        // 실패: 에러 메시지 표시
        error: (Object error, StackTrace stackTrace) =>
            Center(child: Text('문제가 생겼어요: $error')),
        // 성공: 총액 + 지출 목록을 보여 줍니다.
        data: (List<Expense> expenses) {
          // 멤버 목록은 아직 안 불러왔을 수도 있으니, 없으면 빈 목록으로 다룹니다.
          final List<Member> members = membersState.asData?.value ?? <Member>[];

          // 모든 지출 금액을 더해 총액을 구합니다. (int 합계)
          int total = 0;
          for (final Expense expense in expenses) {
            total += expense.amount;
          }

          return Column(
            children: <Widget>[
              // 1) 맨 위 총액 표시 영역
              Container(
                width: double.infinity,
                color: Theme.of(context).colorScheme.primaryContainer,
                padding: const EdgeInsets.all(16),
                child: Text(
                  '총액: ${formatWon(total)}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),

              // 2) 지출 목록 영역 (남은 공간을 모두 차지)
              Expanded(
                child: expenses.isEmpty
                    ? const Center(
                        child: Text(
                          '아직 지출이 없어요.\n오른쪽 아래 + 버튼으로 지출을 기록해 보세요.',
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView.builder(
                        itemCount: expenses.length,
                        itemBuilder: (BuildContext context, int index) {
                          final Expense expense = expenses[index];
                          return ListTile(
                            leading: const Icon(Icons.receipt_long),
                            title: Text(expense.title),
                            // 결제자 이름과 나눌 사람 수를 작게 보여 줍니다.
                            subtitle: Text(
                              '결제: ${_memberName(members, expense.payerId)}'
                              ' · 나눔 ${expense.participantIds.length}명',
                            ),
                            // 오른쪽에는 금액과 삭제 버튼을 둡니다.
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(formatWon(expense.amount)),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  tooltip: '지출 삭제',
                                  onPressed: () {
                                    ref
                                        .read(
                                          expenseListControllerProvider(groupId)
                                              .notifier,
                                        )
                                        .deleteExpense(expense.id);
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      // + 버튼: 새 지출 기록 화면으로 이동
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.goNamed(
          'expenseCreate',
          pathParameters: <String, String>{'groupId': groupId},
        ),
        tooltip: '지출 기록',
        child: const Icon(Icons.add),
      ),
    );
  }

  /// 멤버 id로 멤버 이름을 찾아 돌려줍니다. 못 찾으면 "알 수 없음"을 돌려줍니다.
  String _memberName(List<Member> members, String memberId) {
    for (final Member member in members) {
      if (member.id == memberId) {
        return member.name;
      }
    }
    return '알 수 없음';
  }
}
