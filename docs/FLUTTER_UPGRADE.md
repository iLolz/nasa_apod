# Flutter upgrade — 2026-09-14

The project now uses Flutter 3.47.4 (revision
`9584c6713b324636289d067944a46fd6b49df14b`) and bundled Dart 3.13.3,
upgraded from the installed Flutter 3.44.0 / Dart 3.12.0.
The exact stable version was checked against the [official archive manifest](https://storage.googleapis.com/flutter_infra_release/releases/releases_macos.json).
See `.flutter-version` and the README for the project-local SDK setup.

## Changes

- Updated all direct and development dependencies to current stable compatible releases.
- Migrated `youtube_player_flutter` 9.1.3 to 10.0.1: `fromVideoId`,
  `YoutubePlayerParams`, URL parsing on the controller, and asynchronous `close`.
  Autoplay remains disabled and audio remains unmuted. Unsupported video URLs
  now use the media fallback instead of creating a player with an empty ID.
- Updated `cached_network_image` 3.4.1 to 4.0.0, which requires Dart 3.12 /
  Flutter 3.44 and brings in the standalone design packages.
- Updated Dio 5.9.2 to 5.11.1, Bloc 9.2.0 to 9.2.1, Equatable 2.0.8 to
  2.1.0, Intl 0.20.2 to 0.20.3, and Path Provider 2.1.5 to 2.1.6.
- Applied the new analyzer's initializing-formal migration; the public
  `directoryProvider` named argument remains usable.
- Added the pre-existing missing Android release `INTERNET` permission; it
  was previously declared only in debug/profile manifests.
- Replaced the legacy web loader with `flutter_bootstrap.js`.
- Increased Gradle heap from 1.5 GB to 4 GB after the engine JAR Jetifier
  transform exhausted the old heap. Retained Flutter's generated compatibility
  flags for the existing Android Gradle setup.

## Verification

- Baseline: analysis passed; 34 tests passed and two widget tests failed with
  an incompatible cached `ink_sparkle` shader format.
- New SDK: the complete suite of 38 tests passed (36 existing tests and two
  added video fallback tests).
- Static analysis and formatting checks passed.
- Android debug and release APK builds passed. Release still uses the project's
  existing debug signing configuration; distribution signing is not validated.
- Web release build passed, including Flutter's Wasm dry run. Web was temporarily
  enabled for verification and the original disabled global setting restored.
- No code generators or CI SDK pins exist in this repository.
- Apple deployment targets are now iOS 15 and macOS 12, matching Flutter 3.47.4
  and the upgraded Apple plugins. Flutter also migrated the iOS app to the
  UIScene lifecycle and generated Swift Package Manager integration.
- macOS release build passed, producing `build/macos/Build/Products/Release/nasa_apod.app`.
- iOS release build reached Xcode project migration but could not select a
  destination because no iOS simulator runtime is installed on this host.
- Android API 34 emulator smoke test: app launched using NASA DEMO_KEY,
  loaded the APOD feed, opened video and image detail pages, and navigated back.
  Video playback itself
  remains unverified; the emulator had a transient System UI stall.
- Windows and Linux builds require their respective hosts.

## Remaining version gaps

`flutter pub outdated` reports all direct and development dependencies current.
The two remaining transitive gaps are exact pins in the selected SDK:

| Package | Resolved | Latest | Constraint owner |
| --- | --- | --- | --- |
| material_color_utilities | 0.13.0 | 0.13.1 | Flutter |
| test_api | 0.7.12 | 0.7.14 | flutter_test |

No overrides were added. These should move with a future stable Flutter release.
The Android toolchain uses Gradle 9.3.1 and AGP 9.1.0 with Flutter's temporary
legacy DSL bridge (`android.newDsl=false`, `android.builtInKotlin=false`). The
Kotlin Gradle Plugin is pinned to the latest stable 2.4.20, so the Kotlin
version warning is resolved. Full built-in Kotlin/new DSL mode is blocked by
Flutter 3.47.4's current Gradle plugin integration: built-in mode reports
AGP's bundled KGP 2.2.10 (below Flutter's 2.2.20 minimum), and enabling the new
DSL reaches an incompatible `ApplicationExtension` cast. This bridge keeps the
official stable SDK buildable until a stable Flutter release updates that
integration.

## Migration references

- [Flutter 3.47 breaking changes](https://docs.flutter.dev/release/breaking-changes#released-in-flutter-347)
- [Dart 3.13.3 changelog](https://github.com/dart-lang/sdk/blob/3.13.3/CHANGELOG.md)
- [YouTube player changelog](https://pub.dev/packages/youtube_player_flutter/changelog)
- [Cached network image changelog](https://pub.dev/packages/cached_network_image/changelog)
- [Web initialization](https://docs.flutter.dev/platform-integration/web/initialization)
