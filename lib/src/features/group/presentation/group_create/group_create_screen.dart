// 이 파일은 "모임 만들기" 화면입니다.
// 모임 이름을 입력하고 저장하면 새 모임을 만든 뒤 모임 목록으로 돌아갑니다.
// 글자 입력을 다루는 TextEditingController는 화면이 사라질 때 반드시 dispose 합니다.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nbbang/src/features/group/presentation/group_list/group_list_controller.dart';

/// 새 모임을 만드는 화면입니다.
///
/// 모임 이름을 입력하고 저장하면 모임 목록 화면으로 돌아갑니다.
class GroupCreateScreen extends ConsumerStatefulWidget {
  /// 모임 만들기 화면을 만듭니다.
  const GroupCreateScreen({super.key});

  @override
  ConsumerState<GroupCreateScreen> createState() => _GroupCreateScreenState();
}

/// 모임 만들기 화면의 상태(입력 중인 글자 등)를 담는 클래스입니다.
class _GroupCreateScreenState extends ConsumerState<GroupCreateScreen> {
  // 모임 이름 입력칸을 제어하는 컨트롤러입니다. (dispose 필수)
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    // 화면이 사라질 때 컨트롤러를 정리해 메모리 누수를 막습니다.
    _nameController.dispose();
    super.dispose();
  }

  /// 저장 버튼을 눌렀을 때 실행되는 함수입니다.
  Future<void> _onSave() async {
    // 앞뒤 공백을 지운 이름을 가져옵니다.
    final String name = _nameController.text.trim();

    // 이름이 비어 있으면 저장하지 않고 안내만 합니다.
    if (name.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('모임 이름을 입력해 주세요.')));
      return;
    }

    // Controller에게 새 모임을 추가해 달라고 부탁합니다.
    await ref.read(groupListControllerProvider.notifier).addGroup(name);

    // await 뒤에는 화면이 이미 사라졌을 수 있으므로 mounted를 꼭 확인합니다.
    if (!mounted) {
      return;
    }

    // 저장이 끝나면 모임 목록 화면으로 돌아갑니다.
    context.goNamed('groupList');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('모임 만들기')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // 모임 이름 입력칸
            TextField(
              controller: _nameController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: '모임 이름',
                hintText: '예: 제주도 여행',
                border: OutlineInputBorder(),
              ),
              // 키보드의 완료 버튼을 눌러도 저장되게 합니다.
              onSubmitted: (_) => _onSave(),
            ),
            const SizedBox(height: 16),
            // 저장 버튼
            FilledButton(onPressed: _onSave, child: const Text('저장')),
          ],
        ),
      ),
    );
  }
}
