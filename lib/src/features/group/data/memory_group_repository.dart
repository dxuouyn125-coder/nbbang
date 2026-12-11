// 이 파일은 모임을 "앱 메모리(List)"에 저장하는 저장소입니다.
// 개발 초기 단계에서 Firebase 없이 먼저 동작을 확인하려고 만듭니다.
// 주의: 앱을 껐다 켜면 데이터가 사라집니다. (메모리에만 있으니까요)

import 'package:nbbang/src/features/group/domain/group.dart';
import 'package:nbbang/src/features/group/domain/group_repository.dart';

/// 모임을 메모리(List) 안에 저장하는 저장소입니다.
///
/// GroupRepository 약속을 지켜서, 나중에 Firebase 저장소로
/// 쉽게 바꿔 끼울 수 있습니다.
class MemoryGroupRepository implements GroupRepository {
  // 모임들을 담아 두는 메모리 목록입니다. (앱이 켜져 있는 동안만 유지)
  final List<Group> _groups = <Group>[];

  @override
  Future<List<Group>> fetchGroups() async {
    // 원본 목록이 바깥에서 바뀌지 않도록, 복사본을 만들어 돌려줍니다.
    return List<Group>.unmodifiable(_groups);
  }

  @override
  Future<void> addGroup(Group group) async {
    _groups.add(group);
  }

  @override
  Future<void> deleteGroup(String groupId) async {
    // id가 일치하는 모임을 목록에서 제거합니다.
    _groups.removeWhere((Group group) => group.id == groupId);
  }
}
