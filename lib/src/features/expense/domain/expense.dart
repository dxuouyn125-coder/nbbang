// 이 파일은 "지출(Expense)" 1건을 나타내는 데이터 모델입니다.
// 누가(결제자) 얼마를 냈고, 그 돈을 누가누가 나눠 내는지를 담습니다.
// 금액은 항상 int(원 단위)입니다. (Freezed로 만듭니다)

import 'package:freezed_annotation/freezed_annotation.dart';

part 'expense.freezed.dart';
part 'expense.g.dart';

/// 지출 1건을 나타내는 모델입니다.
///
/// 예: "저녁 고기 30000원, 철수가 냄, 철수·영희·민수가 나눠 냄"
@freezed
abstract class Expense with _$Expense {
  /// 지출을 만들 때 사용하는 생성자입니다.
  const factory Expense({
    /// 지출 고유 번호 (중복되지 않는 값)
    required String id,

    /// 이 지출이 속한 모임의 id
    required String groupId,

    /// 항목 이름 (예: "저녁 고기")
    required String title,

    /// 금액 (원 단위 정수, 예: 30000). double 사용 금지!
    required int amount,

    /// 돈을 낸 사람(결제자)의 멤버 id (1명)
    required String payerId,

    /// 이 돈을 나눠 낼 사람들의 멤버 id 목록
    required List<String> participantIds,

    /// 입력한 날짜와 시간
    required DateTime createdAt,
  }) = _Expense;

  /// JSON 데이터를 Expense 객체로 바꿔 줍니다.
  factory Expense.fromJson(Map<String, dynamic> json) =>
      _$ExpenseFromJson(json);
}
