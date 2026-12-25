# PhotoCurator

[![macOS CI](https://github.com/ecoflac/PhotoCurator/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/ecoflac/PhotoCurator/actions/workflows/ci.yml)

PhotoCurator is a native macOS app for reviewing large photo libraries. Its long-term goal is to find blurry images, exact duplicates, similar shots and bursts, screenshots, and other candidates for cleanup. It will recommend actions for a person to review; it will never delete automatically.

Photo analysis is designed to run on the Mac using Apple frameworks. The app is currently an early foundation: it displays a SwiftUI dashboard and does not access or modify Apple Photos libraries.

## Project principles

- Keep image analysis local. Do not upload images, thumbnails, metadata, or derived features.
- Use only public, supported Apple APIs for Apple Photos access.
- Keep read-only analysis separate from write operations.
- Require a specific, informed human confirmation for every future destructive action.
- Prefer explainable findings with confidence and algorithm-version information over opaque scores.
- Test with synthetic fixtures and mocks, never with a contributor's real photo library.
- Welcome contributions from people and AI agents. Disclose material AI assistance in pull requests.

## Get started

### Requirements

- macOS 14 or newer
- Swift 6 and Swift Package Manager
- A full Xcode installation is recommended for the same SwiftUI and XCTest toolchain used by CI

### Build and launch

```sh
swift build
swift run
```

### Run tests

```sh
swift test
```

The app is currently a Swift Package executable. Packaging, signing, notarization, sandbox entitlements, and App Store distribution have not been implemented.

## Documentation map

- [Product definition and roadmap](docs/PRODUCT.md)
- [Architecture and data flow](docs/ARCHITECTURE.md)
- [Development setup and workflow](docs/DEVELOPMENT.md)
- [Agent instructions](AGENTS.md)
- [Contribution guide](CONTRIBUTING.md)
- [Security reporting](SECURITY.md)

Start with `AGENTS.md` when working in this repository. It points to the required reading order and project invariants.

## Branch and review policy

- `main` is the release-ready branch.
- `develop` is the integration branch for the next release.
- Create short-lived branches from `develop` and open pull requests back to `develop`.
- Release pull requests merge `develop` into `main` after CI passes and a human reviews the changes.
- Direct pushes to `main` and `develop` should be disabled with GitHub branch protection/rulesets once repository administration is configured.
- Every pull request requires passing build and test checks plus human review.

The current branch and repository settings are described in [Development workflow](docs/DEVELOPMENT.md). Branch protection may require an administrator to enable it in GitHub settings.

## License

PhotoCurator is licensed under [GNU GPL-3.0-or-later](LICENSE).
