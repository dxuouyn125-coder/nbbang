// 이 파일은 멤버를 "앱 메모리(List)"에 저장하는 저장소입니다.
// 개발 초기 단계에서 Firebase 없이 먼저 동작을 확인하려고 만듭니다.
// 주의: 앱을 껐다 켜면 데이터가 사라집니다.

import 'package:nbbang/src/features/member/domain/member.dart';
import 'package:nbbang/src/features/member/domain/member_repository.dart';

/// 멤버를 메모리(List) 안에 저장하는 저장소입니다.
class MemoryMemberRepository implements MemberRepository {
  // 모든 모임의 멤버들을 하나의 목록에 담아 둡니다. (groupId로 구분)
  final List<Member> _members = <Member>[];

  @override
  Future<List<Member>> fetchMembers(String groupId) async {
    // 요청한 모임(groupId)에 속한 멤버만 골라서 돌려줍니다.
    return _members
        .where((Member member) => member.groupId == groupId)
        .toList(growable: false);
  }

  @override
  Future<void> addMember(Member member) async {
    _members.add(member);
  }

  @override
  Future<void> deleteMember(String memberId) async {
    // id가 일치하는 멤버를 목록에서 제거합니다.
    _members.removeWhere((Member member) => member.id == memberId);
  }
}
