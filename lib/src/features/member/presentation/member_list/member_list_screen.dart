// 이 파일은 "멤버 목록" 화면입니다.
// 특정 모임(groupId)에 속한 멤버들을 보여 주고,
// 아래 입력칸으로 이름을 적어 멤버를 추가하거나, 휴지통으로 멤버를 삭제합니다.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nbbang/src/features/member/domain/member.dart';
import 'package:nbbang/src/features/member/presentation/member_list/member_list_controller.dart';

/// 특정 모임의 멤버 목록을 보여 주는 화면입니다.
///
/// 어느 모임인지 구분하기 위해 groupId를 받습니다.
/// 이름 입력칸(TextField)을 직접 관리해야 하므로 상태를 가진 위젯으로 만듭니다.
class MemberListScreen extends ConsumerStatefulWidget {
  /// 멤버 목록 화면을 만듭니다.
  const MemberListScreen({required this.groupId, super.key});

  /// 이 화면이 보여 줄 모임의 id입니다.
  final String groupId;

  @override
  ConsumerState<MemberListScreen> createState() => _MemberListScreenState();
}

/// 멤버 목록 화면의 실제 상태(입력칸 등)를 담당하는 부분입니다.
class _MemberListScreenState extends ConsumerState<MemberListScreen> {
  // 멤버 이름을 입력받는 칸을 제어하는 도구입니다.
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    // 화면이 사라질 때 입력칸 도구를 꼭 정리(dispose)해야 메모리가 새지 않습니다.
    _nameController.dispose();
    super.dispose();
  }

  /// 입력칸에 적힌 이름으로 새 멤버를 추가합니다.
  Future<void> _onAddMember() async {
    // 앞뒤 공백을 없앤 이름을 사용합니다.
    final String name = _nameController.text.trim();

    // 이름이 비어 있으면 안내만 하고 멈춥니다.
    if (name.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('멤버 이름을 입력해 주세요.')));
      return;
    }

    // 이 모임(groupId) 전용 Controller에게 멤버 추가를 맡깁니다.
    await ref
        .read(memberListControllerProvider(widget.groupId).notifier)
        .addMember(name);

    // await 뒤에 context를 쓰기 전에는 화면이 아직 살아 있는지 확인합니다.
    if (!mounted) {
      return;
    }

    // 다음 입력을 위해 입력칸을 비웁니다.
    _nameController.clear();
  }

  @override
  Widget build(BuildContext context) {
    // 이 모임(groupId)의 멤버 목록 상태를 지켜봅니다.
    // 상태는 "로딩 중 / 성공(목록) / 실패(에러)" 세 가지일 수 있습니다.
    final AsyncValue<List<Member>> membersState = ref.watch(
      memberListControllerProvider(widget.groupId),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('멤버 목록')),
      body: Column(
        children: <Widget>[
          // 1) 멤버 목록 영역 (화면의 남은 공간을 모두 차지)
          Expanded(
            child: membersState.when(
              // 불러오는 중: 가운데 빙글빙글 도는 표시
              loading: () => const Center(child: CircularProgressIndicator()),
              // 실패: 에러 메시지 표시
              error: (Object error, StackTrace stackTrace) =>
                  Center(child: Text('문제가 생겼어요: $error')),
              // 성공: 실제 멤버 목록을 보여 줍니다.
              data: (List<Member> members) {
                // 멤버가 하나도 없으면 안내 문구를 보여 줍니다.
                if (members.isEmpty) {
                  return const Center(
                    child: Text(
                      '아직 멤버가 없어요.\n아래 칸에 이름을 적어 멤버를 추가해 보세요.',
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                // 멤버가 있으면 리스트로 하나씩 보여 줍니다.
                return ListView.builder(
                  itemCount: members.length,
                  itemBuilder: (BuildContext context, int index) {
                    final Member member = members[index];
                    return ListTile(
                      leading: const Icon(Icons.person),
                      title: Text(member.name),
                      // 휴지통 아이콘을 누르면 이 멤버를 삭제합니다.
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: '멤버 삭제',
                        onPressed: () {
                          ref
                              .read(
                                memberListControllerProvider(widget.groupId)
                                    .notifier,
                              )
                              .deleteMember(member.id);
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // 2) 멤버 추가 입력 영역 (화면 맨 아래 고정)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: <Widget>[
                  // 이름 입력칸 (남은 가로 공간을 모두 차지)
                  Expanded(
                    child: TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: '멤버 이름',
                        hintText: '예: 홍길동',
                        border: OutlineInputBorder(),
                      ),
                      // 키보드의 완료 버튼을 눌러도 바로 추가되게 합니다.
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _onAddMember(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // 추가 버튼
                  FilledButton(
                    onPressed: _onAddMember,
                    child: const Text('추가'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
