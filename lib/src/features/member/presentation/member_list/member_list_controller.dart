// 이 파일은 "멤버 목록"의 상태를 관리하는 Controller입니다.
// 저장소에서 특정 모임(groupId)의 멤버를 불러오고, 추가/삭제한 뒤 화면을 새로 고칩니다.
// 모임마다 멤버 목록이 다르므로, groupId를 생성자로 받는 "family" 형태로 만듭니다.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nbbang/src/features/member/data/member_providers.dart';
import 'package:nbbang/src/features/member/domain/member.dart';
import 'package:nbbang/src/features/member/domain/member_repository.dart';
import 'package:uuid/uuid.dart';

/// 특정 모임의 멤버 목록 상태를 관리하는 Controller입니다.
///
/// 어느 모임의 멤버인지는 생성자로 받은 groupId로 구분합니다.
class MemberListController extends AsyncNotifier<List<Member>> {
  /// 이 Controller가 담당하는 모임의 id를 받아 만듭니다.
  MemberListController(this.groupId);

  /// 이 Controller가 다루는 모임의 id입니다.
  final String groupId;

  // 고유 id(겹치지 않는 번호)를 만들어 주는 도구입니다.
  final Uuid _uuid = const Uuid();

  @override
  Future<List<Member>> build() async {
    // 화면을 처음 열 때, 이 모임(groupId)의 멤버를 불러옵니다.
    final MemberRepository repository = ref.watch(memberRepositoryProvider);
    return repository.fetchMembers(groupId);
  }

  /// 새 멤버를 추가합니다. 이름만 받아서 id는 자동으로 채웁니다.
  Future<void> addMember(String name) async {
    final MemberRepository repository = ref.read(memberRepositoryProvider);

    // 현재 모임(groupId)에 속한 새 멤버를 만듭니다.
    final Member newMember = Member(
      id: _uuid.v4(),
      groupId: groupId,
      name: name,
    );

    await repository.addMember(newMember);
    await _reload();
  }

  /// 멤버 1명을 삭제합니다.
  Future<void> deleteMember(String memberId) async {
    final MemberRepository repository = ref.read(memberRepositoryProvider);
    await repository.deleteMember(memberId);
    await _reload();
  }

  /// 저장소에서 목록을 다시 읽어 와 상태를 갱신하는 내부 도우미입니다.
  Future<void> _reload() async {
    final MemberRepository repository = ref.read(memberRepositoryProvider);
    // 현재 모임(groupId)의 멤버 목록만 다시 불러옵니다.
    state = await AsyncValue.guard(() => repository.fetchMembers(groupId));
  }
}

/// 멤버 목록 Controller를 모임 id별로 꺼내 쓰도록 연결하는 Provider입니다.
///
/// 사용 예: ref.watch(memberListControllerProvider(groupId))
final memberListControllerProvider =
    AsyncNotifierProvider.family<MemberListController, List<Member>, String>(
      MemberListController.new,
    );
