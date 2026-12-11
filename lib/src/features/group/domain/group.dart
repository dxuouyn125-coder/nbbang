// 이 파일은 "모임(Group)" 1개를 나타내는 데이터 모델입니다.
// 모임 이름과 만든 시간을 가집니다. (Freezed로 만듭니다)

import 'package:freezed_annotation/freezed_annotation.dart';

part 'group.freezed.dart';
part 'group.g.dart';

/// 모임 1개를 나타내는 모델입니다.
///
/// 예: "제주도 여행" 이라는 모임 하나.
@freezed
abstract class Group with _$Group {
  /// 모임을 만들 때 사용하는 생성자입니다.
  const factory Group({
    /// 모임 고유 번호 (중복되지 않는 값)
    required String id,

    /// 모임 이름 (예: "제주도 여행")
    required String name,

    /// 모임을 만든 날짜와 시간
    required DateTime createdAt,
  }) = _Group;

  /// Firestore 같은 JSON 데이터를 Group 객체로 바꿔 줍니다.
  factory Group.fromJson(Map<String, dynamic> json) => _$GroupFromJson(json);
}
