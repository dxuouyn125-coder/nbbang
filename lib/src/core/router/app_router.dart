// 이 파일은 go_router로 "화면 이동 지도(경로)"를 정의합니다.
// 어떤 주소(path)로 가면 어떤 화면이 나오는지 여기서 한 곳에 모아 둡니다.

import 'package:go_router/go_router.dart';
import 'package:nbbang/src/features/expense/presentation/expense_create/expense_create_screen.dart';
import 'package:nbbang/src/features/expense/presentation/expense_list/expense_list_screen.dart';
import 'package:nbbang/src/features/group/presentation/group_create/group_create_screen.dart';
import 'package:nbbang/src/features/group/presentation/group_list/group_list_screen.dart';
import 'package:nbbang/src/features/member/presentation/member_list/member_list_screen.dart';
import 'package:nbbang/src/features/settlement/presentation/settlement_result/settlement_result_screen.dart';

/// 앱 전체에서 사용할 화면 이동 규칙(go_router)을 만들어 돌려줍니다.
GoRouter createAppRouter() {
  return GoRouter(
    // 앱을 켜면 가장 먼저 보여 줄 주소입니다.
    initialLocation: '/',
    routes: <RouteBase>[
      // 모임 목록 화면 (앱 첫 화면)
      GoRoute(
        path: '/',
        name: 'groupList',
        builder: (context, state) => const GroupListScreen(),
        routes: <RouteBase>[
          // 모임 만들기 화면: /groups/new
          GoRoute(
            path: 'groups/new',
            name: 'groupCreate',
            builder: (context, state) => const GroupCreateScreen(),
          ),
          // 멤버 목록 화면: /groups/:groupId/members
          GoRoute(
            path: 'groups/:groupId/members',
            name: 'memberList',
            builder: (context, state) {
              // 주소에 들어 있는 groupId 값을 꺼냅니다.
              final String groupId = state.pathParameters['groupId']!;
              return MemberListScreen(groupId: groupId);
            },
          ),
          // 지출 목록 화면: /groups/:groupId/expenses
          GoRoute(
            path: 'groups/:groupId/expenses',
            name: 'expenseList',
            builder: (context, state) {
              final String groupId = state.pathParameters['groupId']!;
              return ExpenseListScreen(groupId: groupId);
            },
            routes: <RouteBase>[
              // 지출 기록 화면: /groups/:groupId/expenses/new
              GoRoute(
                path: 'new',
                name: 'expenseCreate',
                builder: (context, state) {
                  final String groupId = state.pathParameters['groupId']!;
                  return ExpenseCreateScreen(groupId: groupId);
                },
              ),
            ],
          ),
          // 정산 결과 화면: /groups/:groupId/settlement
          GoRoute(
            path: 'groups/:groupId/settlement',
            name: 'settlement',
            builder: (context, state) {
              final String groupId = state.pathParameters['groupId']!;
              return SettlementResultScreen(groupId: groupId);
            },
          ),
        ],
      ),
    ],
  );
}
