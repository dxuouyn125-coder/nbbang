// 이 파일은 앱 전체를 감싸는 최상위 위젯(MaterialApp)을 설정합니다.
// go_router(화면 이동)와 테마(디자인)를 여기에 연결합니다.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nbbang/src/core/router/app_router.dart';
import 'package:nbbang/src/core/theme/app_theme.dart';

/// N빵 앱의 최상위 위젯입니다.
///
/// go_router를 사용하므로 MaterialApp.router 형태로 만듭니다.
class NbbangApp extends StatefulWidget {
  /// 앱 위젯을 만듭니다.
  const NbbangApp({super.key});

  @override
  State<NbbangApp> createState() => _NbbangAppState();
}

/// NbbangApp의 상태를 담는 클래스입니다.
///
/// router는 한 번만 만들어 재사용해야 하므로 State에 보관합니다.
class _NbbangAppState extends State<NbbangApp> {
  // 화면 이동 규칙(go_router)을 한 번만 만들어 둡니다.
  late final GoRouter _router = createAppRouter();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'N빵',
      // 오른쪽 위에 뜨는 'DEBUG' 띠를 숨깁니다. (다른 사람에게 보여 줄 때 깔끔하게)
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: _router,
    );
  }
}
