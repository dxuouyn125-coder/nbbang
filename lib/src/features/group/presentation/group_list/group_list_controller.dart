// 이 파일은 "모임 목록"의 상태를 관리하는 Controller입니다.
// 저장소(Repository)에서 모임 목록을 불러오고, 추가/삭제한 뒤 화면을 새로 고칩니다.
// Riverpod의 AsyncNotifier를 써서 "로딩 중 / 성공 / 실패" 상태를 자동으로 다룹니다.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nbbang/src/features/group/data/group_providers.dart';
import 'package:nbbang/src/features/group/domain/group.dart';
import 'package:nbbang/src/features/group/domain/group_repository.dart';
import 'package:uuid/uuid.dart';

/// 모임 목록 상태를 관리하는 Controller입니다.
///
/// 화면은 이 Controller가 들고 있는 `List<Group>` 상태를 지켜보다가,
/// 값이 바뀌면 자동으로 다시 그려집니다.
class GroupListController extends AsyncNotifier<List<Group>> {
  // 고유 id(겹치지 않는 번호)를 만들어 주는 도구입니다.
  final Uuid _uuid = const Uuid();

  @override
  Future<List<Group>> build() async {
    // 저장소를 꺼내 모임 목록을 불러옵니다. (처음 화면을 열 때 실행됨)
    final GroupRepository repository = ref.watch(groupRepositoryProvider);
    return repository.fetchGroups();
  }

  /// 새 모임을 추가합니다. 이름만 받아서 id와 생성시간은 자동으로 채웁니다.
  Future<void> addGroup(String name) async {
    final GroupRepository repository = ref.read(groupRepositoryProvider);

    // 입력한 이름으로 새 모임 객체를 만듭니다. (id는 자동 생성, 시간은 지금)
    final Group newGroup = Group(
      id: _uuid.v4(),
      name: name,
      createdAt: DateTime.now(),
    );

    await repository.addGroup(newGroup);
    // 저장소가 바뀌었으니 목록을 다시 불러와 화면을 새로 고칩니다.
    await _reload();
  }

  /// 모임 1개를 삭제합니다.
  Future<void> deleteGroup(String groupId) async {
    final GroupRepository repository = ref.read(groupRepositoryProvider);
    await repository.deleteGroup(groupId);
    await _reload();
  }

  /// 저장소에서 목록을 다시 읽어 와 상태를 갱신하는 내부 도우미입니다.
  Future<void> _reload() async {
    final GroupRepository repository = ref.read(groupRepositoryProvider);
    // AsyncValue.guard는 성공/실패를 알아서 상태에 담아 줍니다.
    state = await AsyncValue.guard(repository.fetchGroups);
  }
}

/// 모임 목록 Controller를 앱에서 꺼내 쓰도록 연결하는 Provider입니다.
final AsyncNotifierProvider<GroupListController, List<Group>>
groupListControllerProvider =
    AsyncNotifierProvider<GroupListController, List<Group>>(
      GroupListController.new,
    );
