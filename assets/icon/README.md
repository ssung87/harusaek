# App Icon

여기에 1024×1024 PNG 파일을 `icon.png`로 넣으세요.

## 생성 방법

```
dart run flutter_launcher_icons
```

위 명령이 `android/app/src/main/res/mipmap-*/` 하위에 모든 해상도를 생성합니다.

## 참고

- 투명 배경 권장
- 안전 영역(safe zone): 가장자리 10% 여백
- 적응형 아이콘(Android 8+)을 쓰려면 `pubspec.yaml`의 `flutter_launcher_icons`에
  `adaptive_icon_background`/`adaptive_icon_foreground` 항목을 추가하세요.
