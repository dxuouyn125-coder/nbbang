# N빵 (N-bbang) 💸

> 로그인 없이, 이름만으로 함께 쓴 돈을 **공평하게 1/N 정산**해 주는 모임 정산 앱

여행·회식·모임에서 "누가 얼마 냈고, 누가 누구에게 얼마를 보내면 되는지"를 자동으로 계산해 줍니다.
회원가입이 전혀 없고, 참여자는 **이름만** 등록하면 됩니다.

- 🌐 **웹에서 바로 사용**: https://nbbang-9f1d7.web.app
- 📱 Android 앱(플레이스토어 출시용 AAB) 빌드 지원
- ⬇️ **Android APK 바로 받기**: [nbbang-release.apk 다운로드](https://github.com/dxuouyn125-coder/nbbang/raw/main/dist/nbbang-release.apk) (약 50MB, 서명된 release 빌드)
  - ※ GitHub 파일 페이지에서 "파일이 너무 커서 보여줄 수 없다"고 나오면 정상입니다. 미리보기만 안 될 뿐이며, 위 **다운로드** 링크(또는 파일 페이지의 **Download** 버튼)로 받으면 됩니다.

---

## 1. 서비스 소개

| 항목 | 내용 |
|------|------|
| 앱 서비스명 | N빵 (N-bbang) |
| 한 줄 소개 | 로그인 없는 모임 정산기 |
| 핵심 가치 | "가입 절차 없이, 이름만 넣고 바로 정산" |

### 핵심 규칙 (도메인 정책)
- **로그인/회원가입 없음** — 멤버는 이름만으로 등록합니다.
- **금액은 항상 정수(원 단위)** — 소수점(double)을 쓰지 않습니다.
- **남는 1원은 결제자가 부담** — 10,000원을 3명이 나누면 3,334 / 3,333 / 3,333처럼 나누지 않고, 나누어떨어지지 않는 잔액은 결제한 사람이 가져갑니다.

---

## 2. 주요 기능

1. **모임 관리** — 모임(예: "제주도 여행") 생성 / 삭제
2. **멤버 관리** — 모임별 참여자 이름 등록 / 삭제
3. **지출 기록** — 항목명, 금액, 결제자, 나눠 낼 사람 선택
4. **자동 정산** — 최소 송금 횟수로 "누가 누구에게 얼마" 계산

---

## 3. 기술 스택 (Standard Stack)

| 구분 | 사용 기술 |
|------|-----------|
| Language | Dart (Flutter) |
| 상태 관리 | **Riverpod** (불변 상태, `AsyncNotifier`) |
| 데이터 모델 | **Freezed** (불변 모델 + JSON 직렬화) |
| 라우팅 | **go_router** |
| 데이터베이스 | **Firebase Cloud Firestore** |
| 배포 | **Firebase Hosting** (웹), Google Play (AAB) |
| 린트 | `flutter_lints` (엄격 모드) |

---

## 4. 아키텍처

MVVM + 레이어드 구조를 따르며, 기능(feature) 단위로 폴더를 나눕니다.

```
lib/src/
├── app.dart                 # 최상위 MaterialApp.router 설정
├── core/                    # 공통 (라우터, 테마, 유틸)
│   ├── router/
│   ├── theme/
│   └── utils/
└── features/
    └── [기능이름]/
        ├── data/            # 저장소 구현 (Memory / Firestore), Provider
        ├── domain/          # 모델(Freezed), 저장소 인터페이스(추상 클래스)
        └── presentation/    # 화면(Screen) + 상태관리(Controller)
```

### 저장소 교체(Repository Swap) 패턴
도메인 레이어에 **추상 저장소(interface)** 를 두고, 데이터 레이어에서
`Memory...Repository`(메모리)와 `Firestore...Repository`(서버) 두 구현을 둡니다.
`*_providers.dart`의 **단 한 줄**만 바꾸면 메모리 ↔ 서버가 전환되고,
화면·Controller 코드는 전혀 바뀌지 않습니다.

```dart
// 예: group_providers.dart — 이 한 줄만 바꾸면 저장 위치가 바뀝니다.
return FirestoreGroupRepository();   // 서버(Firestore)
// return MemoryGroupRepository();   // 메모리(테스트/오프라인)
```

### 정산 알고리즘
[`SettlementCalculator`](lib/src/features/settlement/domain/settlement_calculator.dart:12)가
각 멤버의 "받을 돈 / 낼 돈" 잔액을 계산한 뒤, **최소 송금 횟수**로 서로 상계합니다.
나누어떨어지지 않는 잔액은 도메인 규칙대로 결제자가 부담합니다.

---

## 5. 보안 (Firestore 규칙)

로그인이 없는 공개 앱이므로, 서버 측에서 **데이터 모양(스키마) 검증**으로 1차 방어선을 둡니다.
([`firestore.rules`](firestore.rules:1) 참고)

- 앱이 쓰는 3개 컬렉션(`groups`, `members`, `expenses`)만 허용, 그 외 경로는 전부 차단
- 필드 이름/타입 엄격 검사 (`hasOnly`, `is int`, 길이 제한 등)
- 금액은 반드시 `int` + 음수 금지, 참여자 목록은 최소 1명
- 수정(update) 차단 (앱에 수정 기능 없음)

> ⚠️ 한계: 로그인이 없어 read/delete는 누구나 가능합니다. 소규모 지인용으로 적합하며,
> 불특정 다수 서비스로 확장 시 Firebase 인증(익명 로그인 등) 도입이 필요합니다.

---

## 6. 실행 방법

### 사전 준비
- Flutter SDK 설치
- (서버 기능 사용 시) Firebase 프로젝트 및 `flutterfire configure` 완료

### 로컬 실행
```bash
flutter pub get

# Freezed/JSON 코드 생성
dart run build_runner build --delete-conflicting-outputs

# 웹(Chrome)에서 실행 — cloud_firestore는 Windows 데스크톱 미지원이라 web 권장
flutter run -d chrome
```

### 품질 검사 / 테스트
```bash
flutter analyze        # 린트/정적 분석
flutter test           # 단위 테스트 (정산 로직 포함)
```

### 배포 빌드
```bash
# 웹 (Firebase Hosting)
flutter build web --release
firebase deploy --only hosting

# Android (Google Play 업로드용 AAB)
flutter build appbundle --release
# 결과물: build/app/outputs/bundle/release/app-release.aab
```

---

## 7. AI 활용 전략

본 프로젝트는 AI 페어 프로그래밍으로 개발되었습니다.

- **공통 페르소나**: "너는 우리 팀의 시니어 플러터 개발자다. Lint 규칙을 엄격히 준수하라."
- **맥락 주입**: 관련 파일을 참조시켜 전체 문맥 안에서 코드 생성
- **코드 복제 방지**: 생성된 코드를 그대로 붙여넣지 않고, 한 줄씩 이해한 뒤 **한국어 주석(`///`, `//`)** 을 달아 반영
- **AI 코드 리뷰**: `const` 생성자 누락, 불필요한 리빌드, Controller `dispose` 누락, 메모리 누수 가능성 중심 점검

> AI 협업 이력은 별도 프롬프트 로그북으로 관리합니다.

---

## 8. 프로젝트 상태

- [x] 데이터 모델링 (Freezed)
- [x] 화면 라우팅 (go_router)
- [x] 기능 구현 (모임/멤버/지출/정산)
- [x] Firebase Firestore 연동
- [x] 단위 테스트 (정산 로직)
- [x] 웹 배포 (Firebase Hosting)
- [x] Android AAB 빌드
- [x] Firestore 보안 규칙 적용
- [x] CI (GitHub Actions)
