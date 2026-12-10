# NASA APOD

Flutter app that consumes NASA's APOD API and presents a paginated feed of astronomy images and videos, with animated transitions into a richer details screen for each entry.

## Requirements

- Flutter **3.47.4** / Dart **3.13.3**, pinned in `.flutter-version`
- Dart package minimum: 3.12; Flutter minimum: 3.44
- A NASA API key

## Project SDK

Install the pinned SDK in this checkout, then use it for every Flutter/Dart command:

```bash
git clone --depth 1 --branch "$(cat .flutter-version)" https://github.com/flutter/flutter.git .flutter-sdk
export PATH="$PWD/.flutter-sdk/bin:$PATH"
flutter --version
```

The local `.flutter-sdk` directory is ignored by Git. In VS Code, set
`dart.flutterSdkPath` to `.flutter-sdk`. Existing shared SDK installations are unchanged.

## Configuration

The app reads its API configuration from `--dart-define` values:

- `apiKey`
- `baseUrl`

Example:

```bash
flutter run \
  --dart-define=apiKey=YOUR_API_KEY \
  --dart-define=baseUrl=https://api.nasa.gov/
```

If you use VS Code, a minimal `.vscode/launch.json` looks like this:

```json
{
  "configurations": [
    {
      "name": "Debug mode",
      "type": "dart",
      "request": "launch",
      "program": "lib/main.dart",
      "args": [
        "--dart-define",
        "apiKey=YOUR_API_KEY",
        "--dart-define",
        "baseUrl=https://api.nasa.gov/"
      ]
    }
  ]
}
```

## Run

```bash
flutter pub get
flutter run --dart-define=apiKey=YOUR_API_KEY --dart-define=baseUrl=https://api.nasa.gov/
```

## Current Architecture

- `main.dart` bootstraps Flutter bindings, initializes GetIt, and launches the app.
- `src/core` contains shared infrastructure such as Dio setup, formatters, and custom exceptions.
- `src/data` contains remote and local data sources, DTO models, and the repository implementation.
- `src/domain` contains entities, the repository contract, pagination rules, and the use case.
- `src/di` is the composition root.
- `src/presentation` contains the home feed, explicit `HomeState`, `HomeCubit`, error panels, and details UI.

## Current Behavior

- Home feed uses lazy rendering with slivers.
- Home header expands to roughly one-third of the viewport and collapses on scroll.
- Feed items show date and media-type badges. The hero transition follows the image preview.
- APOD JSON parsing runs on a background isolate.
- Metadata is cached locally by pagination window.
- Images and videos are handled separately in the domain model.
- Details media is isolated in a dedicated widget to keep hero and loading behavior stable.
- Details page uses a structured sliver layout with metadata chips and a dedicated reading section.
- Initial-load and pagination errors use a reusable alert-card layout.

## Key UX Decisions

- Image cards use smaller decoded thumbnails for smoother scrolling.
- The home pagination trigger is throttled to avoid repeated load-more calls near the end of the list.
- The details media area keeps stable geometry while loading to avoid layout shift.
- Local metadata cache stores APOD responses by pagination window, while image bytes are still handled by `cached_network_image`.

## Quality

- `flutter analyze` passes
- `flutter test` passes

## Main Dependencies

- `dio` `^5.11.1`
- `bloc` `^9.2.1`
- `flutter_bloc` `^9.1.1`
- `get_it` `^9.2.1`
- `equatable` `^2.1.0`
- `cached_network_image` `^4.0.0`
- `intl` `^0.20.2`
- `path_provider` `^2.1.6`
- `youtube_player_flutter` `^10.0.1`

## Notes

- The app expects valid `apiKey` and `baseUrl` values at startup.
- Local cache stores APOD metadata, not image bytes. Image bytes are still cached by `cached_network_image`.
- Android, iOS, and desktop keep a file cache. Web uses an in-memory metadata cache. YouTube playback stays limited on web.
- For a deeper architecture walkthrough, see [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).
