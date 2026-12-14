# Octave for Apple

Octave is a client for [jellyscale](https://github.com/jellyscale-org/jellyscale). This repository holds the Apple apps, built natively with Swift and SwiftUI in one Xcode project: [Apple TV](app-tv/README.md) now, and iPhone and iPad in the same project.

## Layout

- `Octave.xcodeproj`: the project, kept by hand.
- `app-tv/`: the tvOS app.
- `spec/contract/`: the pinned jellyscale contract ([how to pin a new one](spec/contract/README.md)).
- `spec/cases/`: the behavior rules the apps implement, with their test cases ([rules](spec/cases/README.md)).

Each app's README has its commands.

## Tools

The contract script runs on Node, pinned to 24.22.3 in `mise.toml` and `mise.lock`. Install it with `MISE_LOCKED_SCOPES=project mise install --locked`, then run the script as `mise exec -- node scripts/update-contract.mjs <commit>` or in an activated shell. Xcode, the Swift toolchain that ships with Xcode and the Apple SDKs, including `xcodebuild`, `plutil`, `otool` and `xcrun simctl`, are installed with Xcode 26.6; mise does not manage them.

## Read next

- [PRODUCT.md](PRODUCT.md): what Octave is
- [DESIGN.md](DESIGN.md): the design philosophy every Octave app shares
- [ARCHITECTURE.md](ARCHITECTURE.md): how this app is built
- [AGENTS.md](AGENTS.md): how the work is done
- [SECURITY.md](SECURITY.md): reporting a vulnerability

## License

Octave is free software under the [GNU General Public License, version 3](LICENSE).
