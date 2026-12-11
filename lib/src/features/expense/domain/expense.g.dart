// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Expense _$ExpenseFromJson(Map<String, dynamic> json) => _Expense(
  id: json['id'] as String,
  groupId: json['groupId'] as String,
  title: json['title'] as String,
  amount: (json['amount'] as num).toInt(),
  payerId: json['payerId'] as String,
  participantIds: (json['participantIds'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$ExpenseToJson(_Expense instance) => <String, dynamic>{
  'id': instance.id,
  'groupId': instance.groupId,
  'title': instance.title,
  'amount': instance.amount,
  'payerId': instance.payerId,
  'participantIds': instance.participantIds,
  'createdAt': instance.createdAt.toIso8601String(),
};
