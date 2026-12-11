// 이 파일은 모임을 "Firebase Cloud Firestore(서버)"에 저장하는 저장소입니다.
// 메모리 저장소와 달리, 앱을 껐다 켜도 데이터가 사라지지 않습니다.
// GroupRepository 약속을 똑같이 지키므로, Provider의 한 줄만 바꾸면 교체됩니다.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nbbang/src/features/group/domain/group.dart';
import 'package:nbbang/src/features/group/domain/group_repository.dart';

/// 모임을 Firestore의 'groups' 컬렉션에 저장하는 저장소입니다.
///
/// 각 모임은 Group.id를 문서(document) 이름으로 사용해 저장합니다.
class FirestoreGroupRepository implements GroupRepository {
  // 'groups' 컬렉션을 가리키는 참조입니다. (모임 문서들이 모여 있는 곳)
  final CollectionReference<Map<String, dynamic>> _collection =
      FirebaseFirestore.instance.collection('groups');

  @override
  Future<List<Group>> fetchGroups() async {
    // 컬렉션 안의 모든 문서를 한 번에 읽어 옵니다.
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _collection
        .get();

    // 각 문서의 데이터(Map)를 Group 객체로 바꿔서 목록으로 만듭니다.
    return snapshot.docs
        .map(
          (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
              Group.fromJson(doc.data()),
        )
        .toList(growable: false);
  }

  @override
  Future<void> addGroup(Group group) async {
    // 모임 id를 문서 이름으로 삼아 저장합니다. (같은 id면 덮어쓰기)
    await _collection.doc(group.id).set(group.toJson());
  }

  @override
  Future<void> deleteGroup(String groupId) async {
    // id와 같은 이름의 문서를 찾아 삭제합니다.
    await _collection.doc(groupId).delete();
  }
}
