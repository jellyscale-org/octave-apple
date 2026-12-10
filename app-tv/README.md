# Octave for Apple TV

The tvOS app, in SwiftUI.

## Needs

- A Mac with Xcode 26.6 and the tvOS simulator. Without one, `.github/workflows/apple-tv.yml` builds and launches the app.
- tvOS 26.0 or later.

The project, `Octave.xcodeproj`, is kept by hand: no generator. Files added under `app-tv/Sources/` join the target by themselves.

## Commands

Run from the repository root:

```sh
xcodebuild build -project Octave.xcodeproj -scheme OctaveTV -configuration Release -destination 'generic/platform=tvOS' -derivedDataPath build CODE_SIGNING_ALLOWED=NO
app-tv/scripts/check-release-app.sh build/Build/Products/Release-appletvos/OctaveTV.app

xcodebuild build -project Octave.xcodeproj -scheme OctaveTV -configuration Release -destination 'generic/platform=tvOS Simulator' -derivedDataPath build
app-tv/scripts/launch-on-simulator.sh build/Build/Products/Release-appletvsimulator/OctaveTV.app build/apple-tv-launch.png
```

- `check-release-app.sh` fails on an App Transport Security exception, embedded code (a Debug build has some), or a linked library from outside the system. It knows embedded code by its name or folder only, cannot see statically linked code, and does not read the Release compile conditions.
- `launch-on-simulator.sh` creates its own simulator, launches the app, checks it is still running after 10 s, saves a screenshot and deletes the simulator.
