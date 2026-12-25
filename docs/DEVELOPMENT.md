# Development guide

## Prerequisites

- macOS 14 or newer.
- Swift 6.
- Swift Package Manager, included with Swift.
- Full Xcode for the most representative SwiftUI, XCTest, simulator, signing, and release environment. The GitHub Actions runner provides Xcode.

Check the toolchain:

```sh
swift --version
xcode-select -p
```

The repository currently has no external package dependencies.

## Common commands

```sh
swift package resolve
swift build
swift run
swift test
```

`swift run` launches the SwiftUI executable. The current dashboard is a placeholder and does not ask for Photos permission. For a clean local build, remove `.build` only when there are no build processes using it; it is ignored by Git.

If the active developer directory is only Command Line Tools, `xcodebuild` is unavailable and some SwiftUI macro/XCTest components may be missing. Do not report those checks as passing. Use a full Xcode installation or rely on the macOS CI result.

## Repository map

```text
Package.swift                       SwiftPM manifest and target definitions
Sources/PhotoCurator/                SwiftUI executable source
Tests/PhotoCuratorTests/             XCTest target
docs/PRODUCT.md                      Scope, terminology, user journey, roadmap
docs/ARCHITECTURE.md                 Boundaries, data flow, security, decisions
docs/DEVELOPMENT.md                  This guide
.github/workflows/ci.yml             Build and test workflow
.github/ISSUE_TEMPLATE/              Bug and feature issue forms
.github/PULL_REQUEST_TEMPLATE.md     Pull request checklist
AGENTS.md                            Repository-wide agent instructions
```

## Branch model

- `main`: release-ready snapshots. Avoid direct pushes. Merge only reviewed release pull requests from `develop`.
- `develop`: integration branch for the next release. Feature/fix/documentation pull requests target this branch.
- `feature/<short-name>`, `fix/<short-name>`, `docs/<short-name>`: short-lived work branches created from `develop`.

Example:

```sh
git switch develop
git pull --ff-only
git switch -c docs/agent-guidance
```

Open the PR against `develop`, not `main`. Once GitHub administration is configured, require a passing CI check and at least one human approval on both long-lived branches, dismiss stale approvals after new commits, and block force pushes/deletion. Maintainers should enable these protections in GitHub repository settings; a workflow file alone cannot enforce branch protection.

## CI

`.github/workflows/ci.yml` builds and runs `swift test` on a GitHub-hosted macOS runner for pushes to `main`/`develop` and pull requests targeting either branch. CI is the authoritative check when a contributor's local Apple toolchain lacks Xcode components.

Do not merge while the required workflow is queued, failing, or cancelled. If GitHub reports a runner or infrastructure issue, rerun only after checking the failure details and documenting any persistent issue.

## Testing approach

- Keep domain and algorithm tests deterministic and fast.
- Use synthetic image fixtures generated for the test or clearly licensed fixtures committed specifically for that purpose.
- Mock Photos authorization, asset enumeration, image requests, and write operations.
- Verify cancellation, delayed resources, unavailable originals, stale identifiers, corrupt caches, and partial failures.
- Add negative assertions that a read-only scan cannot invoke write operations.
- Never use a personal Photos library or copy personal images into the repository.

See [Architecture: Testing strategy](ARCHITECTURE.md#testing-strategy) for test layers.

## Swift conventions

- Use Swift 6 strict concurrency intentionally. Prefer immutable values and actor-isolated services over shared mutable state.
- Use descriptive names and small types. Keep SwiftUI views focused on presentation.
- Propagate cancellation and errors instead of hiding them with `try?` or broad catches.
- Make authorization, unavailable data, and partial completion explicit states.
- Keep any thresholds and algorithm versions centralized and testable.
- Add comments to explain non-obvious constraints or safety decisions, not to restate code.

## Documentation and product changes

Update `docs/PRODUCT.md` when product scope or terminology changes. Update `docs/ARCHITECTURE.md` when boundaries, persistence, permissions, data flow, security assumptions, or major technical choices change. Update `docs/DEVELOPMENT.md` when contributor commands or branch/CI behavior changes.

Keep all repository-authored text in English. Preserve the full text of the selected third-party license in `LICENSE`.

## Pull request quality bar

A complete PR includes:

- A clear problem statement and scope.
- Tests for changed behavior and documented limitations.
- Updated docs where behavior or decisions changed.
- Successful CI and human review.
- A disclosure of material AI assistance.
- A final diff free of secrets, personal media, accidental generated files, and unrelated changes.

## Release checklist (future)

Before the first public binary release, maintainers must decide and document versioning, Xcode/app bundling, signing identity, sandbox entitlements, Photos usage descriptions, notarization, artifact checksums, release notes, update mechanism, support policy, and a tested rollback/revocation procedure. Do not publish unsigned experimental artifacts as official releases.
