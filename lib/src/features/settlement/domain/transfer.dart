// 이 파일은 정산 결과 "송금 1건(Transfer)"을 나타내는 모델입니다.
// "누가(from) 누구에게(to) 얼마(amount) 보내면 되는지"를 담습니다.
// 저장용이 아니라, 정산 계산의 결과물을 화면에 보여줄 때 씁니다.

import 'package:freezed_annotation/freezed_annotation.dart';

part 'transfer.freezed.dart';

/// 송금 1건을 나타내는 모델입니다.
///
/// 예: "민수 → 철수 13000원"
@freezed
abstract class Transfer with _$Transfer {
  /// 송금 1건을 만들 때 사용하는 생성자입니다.
  const factory Transfer({
    /// 돈을 보내야 하는 사람의 멤버 id
    required String fromId,

    /// 돈을 받아야 하는 사람의 멤버 id
    required String toId,

    /// 보낼 금액 (원 단위 정수)
    required int amount,
  }) = _Transfer;
}
