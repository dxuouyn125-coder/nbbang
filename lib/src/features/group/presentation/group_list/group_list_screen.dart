// 이 파일은 "모임 목록" 화면입니다.
// 저장소에 들어 있는 모임들을 리스트로 보여 주고,
// 모임을 누르면 지출 목록으로, + 버튼을 누르면 모임 만들기 화면으로 이동합니다.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nbbang/src/features/group/domain/group.dart';
import 'package:nbbang/src/features/group/presentation/group_list/group_list_controller.dart';

/// 모임 목록을 보여 주는 화면입니다.
///
/// 앱의 첫 화면이며, 모임을 누르면 해당 모임의 지출 목록으로 이동합니다.
class GroupListScreen extends ConsumerWidget {
  /// 모임 목록 화면을 만듭니다.
  const GroupListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Controller가 들고 있는 모임 목록 상태를 지켜봅니다.
    // 상태는 "로딩 중 / 성공(목록) / 실패(에러)" 세 가지일 수 있습니다.
    final AsyncValue<List<Group>> groupsState = ref.watch(
      groupListControllerProvider,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('모임 목록')),
      body: groupsState.when(
        // 1) 불러오는 중: 가운데 빙글빙글 도는 표시
        loading: () => const Center(child: CircularProgressIndicator()),
        // 2) 실패: 에러 메시지 표시
        error: (Object error, StackTrace stackTrace) =>
            Center(child: Text('문제가 생겼어요: $error')),
        // 3) 성공: 실제 모임 목록을 보여 줍니다.
        data: (List<Group> groups) {
          // 모임이 하나도 없으면 안내 문구를 보여 줍니다.
          if (groups.isEmpty) {
            return const Center(
              child: Text(
                '아직 모임이 없어요.\n오른쪽 아래 + 버튼으로 모임을 만들어 보세요.',
                textAlign: TextAlign.center,
              ),
            );
          }

          // 모임이 있으면 리스트로 하나씩 보여 줍니다.
          return ListView.builder(
            itemCount: groups.length,
            itemBuilder: (BuildContext context, int index) {
              final Group group = groups[index];
              return ListTile(
                leading: const Icon(Icons.groups),
                title: Text(group.name),
                // 오른쪽에는 "멤버 관리"와 "삭제" 두 개의 버튼을 둡니다.
                trailing: Row(
                  // Row가 가로를 꽉 채우지 않고 아이콘 크기만큼만 차지하게 합니다.
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    // 사람 아이콘을 누르면 이 모임의 멤버 목록으로 이동합니다.
                    IconButton(
                      icon: const Icon(Icons.people_outline),
                      tooltip: '멤버 관리',
                      onPressed: () {
                        context.goNamed(
                          'memberList',
                          pathParameters: <String, String>{'groupId': group.id},
                        );
                      },
                    ),
                    // 휴지통 아이콘을 누르면 이 모임을 삭제합니다.
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: '모임 삭제',
                      onPressed: () {
                        ref
                            .read(groupListControllerProvider.notifier)
                            .deleteGroup(group.id);
                      },
                    ),
                  ],
                ),
                // 모임을 누르면 그 모임의 지출 목록 화면으로 이동합니다.
                onTap: () {
                  context.goNamed(
                    'expenseList',
                    pathParameters: <String, String>{'groupId': group.id},
                  );
                },
              );
            },
          );
        },
      ),
      // + 버튼: 모임 만들기 화면으로 이동
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.goNamed('groupCreate'),
        tooltip: '모임 만들기',
        child: const Icon(Icons.add),
      ),
    );
  }
}
