class AdConfig {
  const AdConfig._();

  // ============================================================
  // 출시 전 본인 AdMob 콘솔에서 발급받은 ID로 교체할 것.
  // - App ID: android/app/build.gradle.kts의 manifestPlaceholders["admobAppId"]
  // - Banner Unit ID: 아래 bannerUnitId 상수
  // ============================================================

  /// Google 공식 테스트 Banner Unit ID. 출시 전 실제 ID로 교체.
  static const String bannerUnitId = 'ca-app-pub-3940256099942544/6300978111';
}
