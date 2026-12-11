// 이 파일은 "정산 결과" 화면입니다.
// SettlementCalculator가 계산한 송금 목록(Transfer)을 "A → B 얼마" 형태로 보여 줍니다.
// 송금에 적힌 멤버 id를 사람이 알아볼 수 있도록, 멤버 목록으로 이름을 찾아서 표시합니다.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nbbang/src/core/utils/money_formatter.dart';
import 'package:nbbang/src/features/member/domain/member.dart';
import 'package:nbbang/src/features/member/presentation/member_list/member_list_controller.dart';
import 'package:nbbang/src/features/settlement/domain/transfer.dart';
import 'package:nbbang/src/features/settlement/presentation/settlement_result/settlement_result_controller.dart';

/// 정산 결과(송금 목록)를 보여 주는 화면입니다.
///
/// 어느 모임을 정산할지 구분하기 위해 groupId를 받습니다.
class SettlementResultScreen extends ConsumerWidget {
  /// 정산 결과 화면을 만듭니다.
  const SettlementResultScreen({required this.groupId, super.key});

  /// 정산할 모임의 id입니다.
  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 이 모임(groupId)의 정산 결과(송금 목록) 상태를 지켜봅니다.
    final AsyncValue<List<Transfer>> transfersState = ref.watch(
      settlementResultControllerProvider(groupId),
    );

    // 송금에 적힌 멤버 id를 이름으로 바꾸려면 멤버 목록도 함께 필요합니다.
    final AsyncValue<List<Member>> membersState = ref.watch(
      memberListControllerProvider(groupId),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('정산 결과')),
      body: transfersState.when(
        // 계산 중: 가운데 빙글빙글 도는 표시
        loading: () => const Center(child: CircularProgressIndicator()),
        // 실패: 에러 메시지 표시
        error: (Object error, StackTrace stackTrace) =>
            Center(child: Text('문제가 생겼어요: $error')),
        // 성공: 송금 목록을 보여 줍니다.
        data: (List<Transfer> transfers) {
          // 멤버 목록은 아직 안 불러왔을 수도 있으니, 없으면 빈 목록으로 다룹니다.
          final List<Member> members = membersState.asData?.value ?? <Member>[];

          // 주고받을 돈이 없으면(모두 정산 완료) 안내 문구를 보여 줍니다.
          if (transfers.isEmpty) {
            return const Center(
              child: Text(
                '정산할 내역이 없어요.\n모두 공평하게 나눴거나, 아직 지출이 없어요.',
                textAlign: TextAlign.center,
              ),
            );
          }

          // 송금 1건씩 "보내는 사람 → 받는 사람 / 금액" 으로 보여 줍니다.
          return ListView.builder(
            itemCount: transfers.length,
            itemBuilder: (BuildContext context, int index) {
              final Transfer transfer = transfers[index];
              final String fromName = _memberName(members, transfer.fromId);
              final String toName = _memberName(members, transfer.toId);
              return ListTile(
                leading: const Icon(Icons.sync_alt),
                title: Text('$fromName → $toName'),
                trailing: Text(
                  formatWon(transfer.amount),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              );
            },
          );
        },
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
