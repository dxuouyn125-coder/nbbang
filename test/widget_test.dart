// 이 파일은 앱이 정상적으로 켜지는지 확인하는 기본 테스트(스모크 테스트)입니다.
// 복잡한 검증 대신 "앱이 에러 없이 뜨고 첫 화면이 보이는지"만 간단히 봅니다.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nbbang/src/app.dart';

void main() {
  testWidgets('앱이 켜지면 모임 목록 화면이 보인다', (WidgetTester tester) async {
    // Riverpod을 쓰므로 ProviderScope로 감싸서 앱을 띄웁니다.
    await tester.pumpWidget(const ProviderScope(child: NbbangApp()));
    // go_router가 첫 프레임 이후 첫 화면을 그리므로 한 번 더 기다립니다.
    await tester.pumpAndSettle();

    // 첫 화면(모임 목록)의 제목이 보이는지 확인합니다.
    expect(find.text('모임 목록'), findsOneWidget);
  });
}
