import 'package:flutter/foundation.dart';

class AdConfig {
  const AdConfig._();

  // Google 공식 테스트 ID. 디버그/프로파일 빌드에서 사용 (개발 중 본인이
  // 실제 광고를 보거나 클릭하면 정책 위반이라 별도로 분리).
  static const String _testBannerUnitId =
      'ca-app-pub-3940256099942544/6300978111';

  // 실제 출시용 Banner Unit ID (AdMob 콘솔 발급).
  static const String _prodBannerUnitId =
      'ca-app-pub-6922989701218250/6066578457';

  static String get bannerUnitId =>
      kReleaseMode ? _prodBannerUnitId : _testBannerUnitId;
}
