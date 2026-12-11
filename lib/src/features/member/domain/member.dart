// 이 파일은 "멤버(Member)" 1명을 나타내는 데이터 모델입니다.
// 로그인 없이 그냥 "이름"만 등록합니다. (Freezed로 만듭니다)

import 'package:freezed_annotation/freezed_annotation.dart';

part 'member.freezed.dart';
part 'member.g.dart';

/// 모임에 참여하는 멤버 1명을 나타내는 모델입니다.
///
/// 예: "철수" 라는 멤버 한 명.
@freezed
abstract class Member with _$Member {
  /// 멤버를 만들 때 사용하는 생성자입니다.
  const factory Member({
    /// 멤버 고유 번호 (중복되지 않는 값)
    required String id,

    /// 이 멤버가 속한 모임의 id (Group.id와 연결됨)
    required String groupId,

    /// 멤버 이름 (예: "철수")
    required String name,
  }) = _Member;

  /// JSON 데이터를 Member 객체로 바꿔 줍니다.
  factory Member.fromJson(Map<String, dynamic> json) => _$MemberFromJson(json);
}
