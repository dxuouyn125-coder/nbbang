// 이 파일은 앱 전체에서 함께 쓰는 색상/글꼴 등 디자인 설정을 담습니다.

import 'package:flutter/material.dart';

/// 앱 전체에 적용할 테마를 만들어 주는 도구 모음입니다.
abstract class AppTheme {
  /// 밝은(라이트) 테마를 만들어 돌려줍니다.
  static ThemeData light() {
    // 하나의 기준 색(seed)에서 조화로운 색 팔레트를 자동으로 만듭니다.
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF3F51B5),
    );

    return ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
      appBarTheme: const AppBarThemeData(centerTitle: true),
    );
  }
}
