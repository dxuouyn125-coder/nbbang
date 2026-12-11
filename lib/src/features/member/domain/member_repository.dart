// 이 파일은 "멤버 저장소가 반드시 지켜야 할 약속(규칙)"을 정한 추상 클래스입니다.
// 실제 저장 방식(메모리/Firebase)은 여기서 정하지 않고 기능 목록만 정합니다.

import 'package:nbbang/src/features/member/domain/member.dart';

/// 멤버(Member) 데이터를 저장하고 꺼내 오는 저장소의 약속입니다.
abstract class MemberRepository {
  /// 특정 모임(groupId)에 속한 멤버 목록을 가져옵니다.
  Future<List<Member>> fetchMembers(String groupId);

  /// 멤버 1명을 새로 추가합니다.
  Future<void> addMember(Member member);

  /// 멤버 1명을 id로 찾아 삭제합니다.
  Future<void> deleteMember(String memberId);
}
