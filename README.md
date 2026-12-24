# Octave for Apple

Octave is a client for [jellyscale](https://github.com/jellyscale-org/jellyscale). This repository holds the Apple apps, built natively with Swift and SwiftUI in one Xcode project: [Apple TV](app-tv/README.md) now, and iPhone and iPad in the same project.

## Layout

- `Octave.xcodeproj`: the project, kept by hand.
- `app-tv/`: the tvOS app.
- `Packages/`: Swift packages the apps share: the contract's models (`Contract`) and the design language's rules (`DesignLanguage`). The app does not link them yet.
- `spec/contract/`: the pinned jellyscale contract ([how to pin a new one](spec/contract/README.md)).
- `spec/cases/`: the behavior rules the apps implement, with their test cases ([rules](spec/cases/README.md)).

Each app's README has its commands.

## Tools

`mise.toml` and `mise.lock` pin Node 24.22.3 for the contract script and, on Linux, Swift 6.3.3 (the version in Xcode 26.6) for the package tests. Install Node with `MISE_LOCKED_SCOPES=project mise install --locked node`, then run the script as `mise exec node -- node scripts/update-contract.mjs <commit>` or in an activated shell. Xcode, the Swift toolchain that ships with Xcode and the Apple SDKs, including `xcodebuild`, `plutil`, `otool` and `xcrun simctl`, are installed with Xcode 26.6; mise does not manage them.

## Package tests

On Ubuntu 22.04, which CI runs:

```sh
MISE_LOCKED_SCOPES=project mise install --locked swift
mise exec swift -- swift test --package-path Packages/Contract
mise exec swift -- swift test --package-path Packages/DesignLanguage
```

Where that build of Swift cannot run, as on Arch Linux, use the official image of the same version, and change its digest when the pin changes:

```sh
podman run --rm -v "$PWD":/work -w /work docker.io/library/swift:6.3.3-jammy@sha256:1728b701d8758d68ce488b195c8bcc545c3a886f36042c3dc64554a9ea625b83 swift test --package-path Packages/Contract
```

The tests read their cases from `spec/`, so mount the whole repository.

## Read next

- [PRODUCT.md](PRODUCT.md): what Octave is
- [DESIGN.md](DESIGN.md): the design philosophy every Octave app shares
- [ARCHITECTURE.md](ARCHITECTURE.md): how this app is built
- [AGENTS.md](AGENTS.md): how the work is done
- [SECURITY.md](SECURITY.md): reporting a vulnerability

## License

Octave is free software under the [GNU General Public License, version 3](LICENSE).
