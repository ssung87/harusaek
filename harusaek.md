# 하루색 — 작업 목록

> 마지막 업데이트: 2026-05-13

---

## Phase 0. 사전 준비 (착수 전)

### 계정 & 도구
- [ ] Google Play 개발자 계정 등록 ($25 일회성) https://play.google.com/console
- [ ] Firebase 프로젝트 생성 (Spark 무료 플랜)
- [ ] AdMob 계정 생성 및 앱 등록 (앱 ID 발급)
- [ ] Figma 계정 준비 (무료 티어)
- [ ] GitHub 레포지토리 생성 (private)

### 개발 환경
- [ ] Flutter SDK 설치 및 최신 버전 확인 (`flutter doctor`)
- [ ] Android Studio 설치 (에뮬레이터 설정)
- [ ] VS Code + Flutter 확장 설치
- [ ] Firebase CLI 설치 (`npm install -g firebase-tools`)
- [ ] FlutterFire CLI 설치 (`dart pub global activate flutterfire_cli`)

### 프로젝트 초기 설정
- [ ] `flutter create today_temp` 프로젝트 생성
- [ ] `flutterfire configure` 로 Firebase 연결
- [ ] `pubspec.yaml` 기본 패키지 추가
  - [ ] `firebase_core`
  - [ ] `firebase_auth`
  - [ ] `cloud_firestore`
  - [ ] `firebase_messaging`
  - [ ] `google_sign_in`
  - [ ] `riverpod` / `flutter_riverpod`
  - [ ] `hive` + `hive_flutter` (로컬 캐시)
  - [ ] `google_mobile_ads`
  - [ ] `flutter_local_notifications`
  - [ ] `shared_preferences`
  - [ ] `intl`
- [ ] 폴더 구조 잡기
  ```
  lib/
  ├── main.dart
  ├── app.dart
  ├── core/
  │   ├── theme/
  │   ├── router/
  │   └── utils/
  ├── features/
  │   ├── auth/
  │   ├── entry/       ← 한 줄 기록
  │   ├── heatmap/
  │   ├── streak/
  │   ├── review/      ← 월별 회고
  │   └── settings/
  └── shared/
      ├── widgets/
      └── models/
  ```
- [ ] `analysis_options.yaml` lint 규칙 설정
- [ ] Git 초기 커밋

---

## Phase 1. MVP 개발 (6주 목표)

### 1주차 — 인증 & 기반

#### Firebase Auth + 구글 로그인
- [ ] `GoogleSignIn` 연동 구현
- [ ] Firebase Auth 상태 스트림 Riverpod Provider로 래핑
- [ ] 로그인 / 로그아웃 처리
- [ ] `users/{uid}` Firestore 문서 최초 생성 로직
  - [ ] 필드: `createdAt`, `streakCount`, `maxStreak`, `lastEntryDate`

#### 라우팅
- [ ] `go_router` 설치 및 기본 라우트 정의
  - `/` → 스플래시
  - `/onboarding` → 온보딩
  - `/home` → 메인
  - `/heatmap` → 연간 히트맵
  - `/review` → 월별 회고
  - `/settings` → 설정
- [ ] 인증 상태에 따른 리다이렉트 처리

#### 테마 & 디자인 시스템
- [ ] `ThemeData` 라이트 / 다크 모드 정의
- [ ] 기분 색상 5종 상수 정의
  ```dart
  // red, orange, yellow, green, blue, none
  ```
- [ ] 공통 폰트, 간격, radius 상수 정의

---

### 2주차 — 핵심 기록 화면

#### Entry 모델 & Firestore CRUD
- [ ] `Entry` 모델 클래스 정의
  ```dart
  class Entry {
    final String date;   // "2026-05-13"
    final String text;   // 최대 100자
    final String mood;   // red|orange|yellow|green|blue|none
    final String? photoUrl;
    final DateTime createdAt;
  }
  ```
- [ ] `entries/{YYYY-MM-DD}` 문서 저장 (`setDoc` merge)
- [ ] 오늘 Entry 읽기
- [ ] 당일 수정 허용 (당일 자정까지)
- [ ] Hive 로컬 캐시 — 오프라인 먼저 저장 후 Firestore 동기화

#### 메인 화면 UI
- [ ] 오늘 날짜 헤더 표시
- [ ] 한 줄 텍스트 입력 필드 (maxLength: 100)
  - [ ] 앱 열릴 때 자동 포커스 (미작성 시)
  - [ ] 글자 수 카운터 표시
- [ ] 기분 색상 선택 5개 버튼 (선택 안 해도 저장 가능)
- [ ] 저장 버튼 → 완료 애니메이션
- [ ] 오늘 이미 작성된 경우 → 내용 표시 모드 전환
- [ ] 스트릭 카운터 상단 표시

#### 오전 5시 기준 하루 리셋
- [ ] 날짜 계산 유틸 함수 구현 (오전 5시 기준)

---

### 3주차 — 연간 히트맵

#### 히트맵 로직
- [ ] 해당 연도 전체 Entry 목록 Firestore 쿼리
- [ ] 365일 날짜 그리드 데이터 구조 생성
- [ ] 기분 색상 → 히트맵 셀 색상 매핑

#### 히트맵 UI
- [ ] GitHub 스타일 주차별 그리드 레이아웃
- [ ] 셀 크기: 작성 날(해당 색) / 미작성(회색) / 미래(비어있음)
- [ ] 월 라벨 표시 (1월~12월)
- [ ] 특정 날 탭 → 해당 Entry 내용 팝업
- [ ] 연도 전환 버튼 (올해 / 작년)
- [ ] 로딩 중 스켈레톤 UI

---

### 4주차 — 스트릭 & 알림

#### 스트릭 로직
- [ ] 매 저장 시 스트릭 계산 및 Firestore 업데이트
  - [ ] 어제 작성 있으면 +1
  - [ ] 어제 없으면 1로 리셋
  - [ ] `maxStreak` 경신 시 업데이트
- [ ] 유예권 로직 (월 1회)
  - [ ] `graceUsedAt` 필드로 월별 1회 제한
  - [ ] 유예권 사용 시 스트릭 유지
- [ ] 스트릭 달성 축하: 3일 / 7일 / 30일 / 100일
  - [ ] 달성 감지 로직
  - [ ] 축하 애니메이션 (`lottie` 패키지 or 커스텀)

#### 로컬 알림
- [ ] `flutter_local_notifications` 설정 (Android / iOS 권한)
- [ ] 매일 정해진 시간에 알림 스케줄링
- [ ] 알림 문구 30개 로테이션 배열 정의
- [ ] 알림 탭 시 앱 → 메인 화면 오픈

---

### 5주차 — 월별 회고 & 광고

#### 월별 회고 화면
- [ ] 해당 월 Entry 목록 조회
- [ ] 기분 색상 분포 계산 (각 색상 몇 %)
- [ ] 수평 바 차트 구현 (fl_chart 패키지)
- [ ] "이번 달 가장 많은 감정: 🟢 초록 (안정)" 요약 텍스트
- [ ] 월별 작성률 표시 (예: "31일 중 24일 기록")
- [ ] 이전 / 다음 월 전환

#### AdMob 광고 연동
- [ ] AdMob 앱 ID `AndroidManifest.xml` 등록
- [ ] 배너 광고 위젯 공통 컴포넌트화
- [ ] 배치 위치별 광고 Unit ID 발급 및 적용
  - [ ] 월별 회고 화면 상단 배너
  - [ ] 연간 히트맵 하단 배너
- [ ] 전면 광고 (스트릭 달성 후)
  - [ ] 로드 → 달성 애니메이션 → 광고 노출 순서
- [ ] 테스트 광고 ID로 개발 중 확인
- [ ] 릴리즈 빌드 시 실제 광고 ID로 교체

---

### 6주차 — QA & 출시 준비

#### 온보딩
- [ ] 온보딩 슬라이드 3장 UI
  1. "오늘 하루, 한 문장으로 충분해요"
  2. "1년 후, 내 인생이 색으로 보여요" (히트맵 프리뷰)
  3. "딱 5초만 투자해요" (스트릭 미리보기)
- [ ] 마지막 슬라이드 → 구글 로그인 → 알림 시간 설정 → 메인
- [ ] `shared_preferences`로 온보딩 완료 여부 저장
- [ ] 첫 저장 후 "첫 번째 기록이에요 🎉" 메시지

#### 설정 화면
- [ ] 알림 시간 변경 (TimePicker)
- [ ] 알림 온/오프 토글
- [ ] 유예권 남은 횟수 표시
- [ ] 데이터 내보내기 (텍스트 파일로 Export)
- [ ] 계정 정보 표시
- [ ] 로그아웃

#### QA 체크리스트
- [ ] 신규 설치 → 온보딩 → 첫 기록 플로우 전체 통과
- [ ] 재설치 후 데이터 복구 확인 (Firestore 동기화)
- [ ] 오프라인 상태에서 기록 → 온라인 복귀 후 동기화 확인
- [ ] 자정 기준 날짜 전환 테스트 (오전 5시 리셋)
- [ ] 스트릭 계산 엣지 케이스
  - [ ] 첫 기록
  - [ ] 하루 건너뜀 후 재기록
  - [ ] 유예권 사용
- [ ] 다크 모드 전체 화면 점검
- [ ] Galaxy S 시리즈 / Pixel 기기 에뮬레이터 테스트
- [ ] 광고 표시 확인 (테스트 ID)
- [ ] 앱 강제 종료 후 재시작 상태 복원 확인
- [ ] 100자 초과 입력 차단 확인

#### 스토어 등록 준비
- [ ] 앱 아이콘 제작 (1024×1024, 각 해상도)
- [ ] 스크린샷 5장 (Phone 기준)
  - [ ] 메인 기록 화면
  - [ ] 연간 히트맵
  - [ ] 스트릭 달성
  - [ ] 월별 회고
  - [ ] 다크 모드
- [ ] 앱 설명 작성 (한국어)
  - [ ] 짧은 설명 (80자 이내)
  - [ ] 전체 설명 (4000자 이내)
- [ ] 키워드 리스트 확정 (일기, 감정일기, 하루일기, 스트릭, 기분기록 등)
- [ ] 개인정보처리방침 페이지 작성 (GitHub Pages 또는 Notion 공개 페이지)
- [ ] 릴리즈 빌드 생성 (`flutter build appbundle --release`)
- [ ] 서명 키스토어 생성 및 안전한 곳에 백업
- [ ] Google Play Console 내부 테스트 트랙 업로드
- [ ] 내부 테스트 완료 → 프로덕션 트랙 제출

---

## Phase 2. 출시 후 운영 (7~10주차)

### 출시 직후 (7~8주차)
- [ ] Firebase Crashlytics 연동 → 크래시 모니터링
- [ ] Firebase Analytics 이벤트 정의 및 확인
  - [ ] `entry_saved` (기록 저장)
  - [ ] `streak_milestone` (스트릭 달성, milestone 파라미터)
  - [ ] `heatmap_viewed`
  - [ ] `review_viewed`
  - [ ] `ad_impression` (광고 노출)
- [ ] 스토어 리뷰 초기 모니터링 (매일 확인)
- [ ] D1 · D3 · D7 푸시 알림 문구 A/B 테스트 설계
- [ ] 초기 유저 피드백 수집 (오픈채팅 또는 이메일)

### 업데이트 v1.1 (9~10주차)
- [ ] 사진 첨부 기능
  - [ ] `image_picker` 패키지 추가
  - [ ] Firebase Storage 업로드 로직
  - [ ] 히트맵 사진 있는 날 아이콘 표시
  - [ ] 이미지 압축 처리 (최대 800px, 80% 품질)
- [ ] 키워드 통계 화면
  - [ ] 형태소 분석 없이 단순 단어 빈도 계산 (공백 기준 split)
  - [ ] 이번 달 Top 5 단어 표시
- [ ] Android 홈 화면 위젯 (`home_widget` 패키지)
  - [ ] 미작성 상태: "오늘의 한 줄을 남겨보세요"
  - [ ] 작성 완료 상태: 오늘 문장 미리보기

---

## Phase 3. v2.0 기능 (출시 후 3~6개월)

- [ ] AI 월간 회고 (Anthropic API)
  - [ ] API 키 환경변수 관리 (Firebase Remote Config 활용)
  - [ ] 한 달치 Entry 텍스트 → Claude API → 회고 문단 생성
  - [ ] 월 1회 무료, 추가 사용 시 보상형 광고 시청 후 해금
  - [ ] 생성된 회고 Firestore 캐싱 (재생성 방지)
- [ ] 과거의 오늘 알림
  - [ ] 1년 전 Entry 존재 시 푸시 알림 발송
  - [ ] "1년 전 오늘 당신은: {text}" 형식
- [ ] iOS 출시
  - [ ] Apple Developer 계정 등록
  - [ ] `flutterfire configure` iOS 타겟 추가
  - [ ] iOS 권한 설정 (알림, 사진첩)
  - [ ] TestFlight 베타 배포
  - [ ] App Store Connect 제출

---

## 백로그 (미정)

- [ ] 프리미엄 플랜 (월 1,900원) — 광고 제거 + AI 무제한
- [ ] 테마 팩 인앱결제 — 히트맵 색상 테마
- [ ] 잠금 화면 위젯 (Android 13+)
- [ ] 연간 회고 PDF 내보내기
- [ ] Watch OS 컴패니언 앱 (간편 기록)

---

## 참고 링크

| 항목 | URL |
|---|---|
| Firebase Console | https://console.firebase.google.com |
| Google Play Console | https://play.google.com/console |
| AdMob Console | https://apps.admob.com |
| FlutterFire 문서 | https://firebase.flutter.dev |
| flutter_local_notifications | https://pub.dev/packages/flutter_local_notifications |
| fl_chart | https://pub.dev/packages/fl_chart |
| go_router | https://pub.dev/packages/go_router |
| home_widget | https://pub.dev/packages/home_widget |

---

*체크리스트 업데이트 시 날짜 기록할 것*
