// 이 파일은 앱의 시작점(entry point)입니다.
// Firebase를 먼저 켠 뒤, Riverpod(ProviderScope)으로 앱을 감싸 실행합니다.

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nbbang/firebase_options.dart';
import 'package:nbbang/src/app.dart';

/// 앱을 실행하는 main 함수입니다.
Future<void> main() async {
  // runApp 전에 Flutter 엔진 준비를 보장합니다. (await를 쓰기 위해 필요)
  WidgetsFlutterBinding.ensureInitialized();

  // flutterfire가 만들어 준 설정으로 Firebase를 켭니다.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const ProviderScope(child: NbbangApp()));
}
