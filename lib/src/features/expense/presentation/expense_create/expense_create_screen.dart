// 이 파일은 "지출 기록" 화면입니다.
// 항목(이름), 금액(숫자만 받아 int로 변환), 결제자(1명), 나눌 사람(여러 명)을 입력받아
// 새 지출을 저장한 뒤 지출 목록으로 돌아갑니다.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nbbang/src/features/expense/presentation/expense_list/expense_list_controller.dart';
import 'package:nbbang/src/features/member/domain/member.dart';
import 'package:nbbang/src/features/member/presentation/member_list/member_list_controller.dart';

/// 새 지출을 입력하는 화면입니다.
///
/// 어느 모임에 지출을 넣을지 구분하기 위해 groupId를 받습니다.
/// 입력칸(TextEditingController)을 다뤄야 하므로 상태를 가진 위젯으로 만듭니다.
class ExpenseCreateScreen extends ConsumerStatefulWidget {
  /// 지출 기록 화면을 만듭니다.
  const ExpenseCreateScreen({required this.groupId, super.key});

  /// 지출을 추가할 모임의 id입니다.
  final String groupId;

  @override
  ConsumerState<ExpenseCreateScreen> createState() =>
      _ExpenseCreateScreenState();
}

/// 지출 기록 화면의 실제 상태(입력칸, 선택값 등)를 담당하는 부분입니다.
class _ExpenseCreateScreenState extends ConsumerState<ExpenseCreateScreen> {
  // 항목 이름을 입력받는 칸을 제어하는 도구입니다.
  final TextEditingController _titleController = TextEditingController();

  // 금액을 입력받는 칸을 제어하는 도구입니다. (숫자만 받습니다)
  final TextEditingController _amountController = TextEditingController();

  // 현재 선택된 결제자(1명)의 멤버 id입니다. 아직 안 골랐으면 null.
  String? _payerId;

  // 돈을 나눠 낼 사람들의 멤버 id를 담는 모음입니다. (중복 없이)
  final Set<String> _participantIds = <String>{};

  @override
  void dispose() {
    // 화면이 사라질 때 입력칸 도구들을 꼭 정리(dispose)해야 메모리가 새지 않습니다.
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  /// 입력한 내용으로 새 지출을 저장합니다.
  Future<void> _onSave() async {
    final String title = _titleController.text.trim();
    // 금액 글자에서 숫자가 아닌 글자는 모두 지운 뒤 int로 바꿉니다.
    final String amountDigits = _amountController.text.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );
    final int amount = int.tryParse(amountDigits) ?? 0;

    // 입력값이 올바른지 하나씩 확인합니다.
    if (title.isEmpty) {
      _showMessage('항목 이름을 입력해 주세요.');
      return;
    }
    if (amount <= 0) {
      _showMessage('금액을 올바르게 입력해 주세요.');
      return;
    }
    if (_payerId == null) {
      _showMessage('결제자를 선택해 주세요.');
      return;
    }
    if (_participantIds.isEmpty) {
      _showMessage('나눌 사람을 1명 이상 선택해 주세요.');
      return;
    }

    // 이 모임(groupId) 전용 Controller에게 지출 추가를 맡깁니다.
    await ref
        .read(expenseListControllerProvider(widget.groupId).notifier)
        .addExpense(
          title: title,
          amount: amount,
          payerId: _payerId!,
          participantIds: _participantIds.toList(growable: false),
        );

    // await 뒤에 context를 쓰기 전에는 화면이 아직 살아 있는지 확인합니다.
    if (!mounted) {
      return;
    }

    // 저장이 끝나면 지출 목록 화면으로 돌아갑니다.
    context.goNamed(
      'expenseList',
      pathParameters: <String, String>{'groupId': widget.groupId},
    );
  }

  /// 화면 아래에 잠깐 뜨는 안내 메시지(SnackBar)를 보여 줍니다.
  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    // 결제자/나눌 사람을 고르려면 이 모임의 멤버 목록이 필요합니다.
    final AsyncValue<List<Member>> membersState = ref.watch(
      memberListControllerProvider(widget.groupId),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('지출 기록')),
      body: membersState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stackTrace) =>
            Center(child: Text('문제가 생겼어요: $error')),
        data: (List<Member> members) {
          // 멤버가 한 명도 없으면 지출을 기록할 수 없으므로 안내만 합니다.
          if (members.isEmpty) {
            return const Center(
              child: Text(
                '먼저 멤버를 추가해 주세요.\n(모임 목록의 사람 아이콘으로 멤버를 등록할 수 있어요.)',
                textAlign: TextAlign.center,
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              // 1) 항목 이름 입력
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: '항목',
                  hintText: '예: 저녁 고기',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // 2) 금액 입력 (숫자만 받도록 제한)
              TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                // 숫자(0~9) 외의 글자는 입력 자체를 막습니다.
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                ],
                decoration: const InputDecoration(
                  labelText: '금액(원)',
                  hintText: '예: 30000',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),

              // 3) 결제자 선택 (1명만 고를 수 있는 라디오 형태)
              Text('결제자 (1명)', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              // RadioGroup으로 라디오 묶음을 감싸, 하나만 선택되도록 관리합니다.
              RadioGroup<String>(
                groupValue: _payerId,
                onChanged: (String? value) {
                  // 선택이 바뀌면 화면을 다시 그립니다.
                  setState(() {
                    _payerId = value;
                  });
                },
                child: Column(
                  children: members
                      .map((Member member) {
                        return RadioListTile<String>(
                          title: Text(member.name),
                          value: member.id,
                        );
                      })
                      .toList(growable: false),
                ),
              ),
              const SizedBox(height: 24),

              // 4) 나눌 사람 선택 (여러 명 고를 수 있는 체크박스 형태)
              Text(
                '나눌 사람 (여러 명)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ...members.map((Member member) {
                // 이 멤버가 현재 "나눌 사람"에 포함되어 있는지 확인합니다.
                final bool isChecked = _participantIds.contains(member.id);
                return CheckboxListTile(
                  title: Text(member.name),
                  value: isChecked,
                  onChanged: (bool? checked) {
                    setState(() {
                      // 체크하면 모음에 넣고, 해제하면 모음에서 뺍니다.
                      if (checked ?? false) {
                        _participantIds.add(member.id);
                      } else {
                        _participantIds.remove(member.id);
                      }
                    });
                  },
                );
              }),
              const SizedBox(height: 24),

              // 5) 저장 버튼
              FilledButton(onPressed: _onSave, child: const Text('저장')),
            ],
          );
        },
      ),
    );
  }
}
