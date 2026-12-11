// 이 파일은 "모임 저장소가 반드시 지켜야 할 약속(규칙)"을 정한 추상 클래스입니다.
// 실제로 어떻게 저장하는지(메모리인지 Firebase인지)는 여기서 정하지 않고,
// "이런 기능들이 꼭 있어야 한다"는 목록만 정합니다.

import 'package:nbbang/src/features/group/domain/group.dart';

/// 모임(Group) 데이터를 저장하고 꺼내 오는 저장소의 약속입니다.
///
/// 이 약속을 지키는 저장소는 두 종류를 만들 예정입니다.
/// 1) 메모리 저장소 (앱을 끄면 사라짐, 개발 초기용)
/// 2) Firebase 저장소 (마지막 단계에서 교체)
abstract class GroupRepository {
  /// 지금까지 만든 모든 모임 목록을 가져옵니다.
  Future<List<Group>> fetchGroups();

  /// 모임 1개를 새로 추가합니다.
  Future<void> addGroup(Group group);

  /// 모임 1개를 id로 찾아 삭제합니다.
  Future<void> deleteGroup(String groupId);
}
