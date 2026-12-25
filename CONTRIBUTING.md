# Contributing to PhotoCurator

Contributions from people and AI agents are welcome. Read `AGENTS.md`, `docs/PRODUCT.md`, `docs/ARCHITECTURE.md`, and `docs/DEVELOPMENT.md` before making a substantial change.

## Before you start

- Search existing issues and pull requests to avoid duplicate work.
- Open an issue for a substantial feature, a behavior change, or an architectural proposal.
- For a security vulnerability, follow `SECURITY.md`; do not open a public issue with exploitable details.
- Confirm that the proposed work follows the local-only, supported-API, and no-automatic-deletion principles.

## Branch and pull request workflow

1. Create a short-lived branch from `develop`, using a descriptive name such as `feature/similarity-review` or `docs/privacy-model`.
2. Keep the change focused. Avoid mixing unrelated refactors with a feature or fix.
3. Add or update tests for behavior changes. Use mocks and synthetic image fixtures only.
4. Run `swift build` and `swift test` where the local toolchain supports them. State any unavailable checks and their reason in the PR.
5. Open a pull request targeting `develop`. Fill in `.github/PULL_REQUEST_TEMPLATE.md` and link the relevant issue.
6. Wait for CI and human review. Address feedback with follow-up commits; do not self-merge unless maintainers have explicitly established that policy.

Release pull requests target `main` and merge the reviewed `develop` branch. Do not push directly to `main` or `develop` once branch protections are enabled.

## Code and data requirements

- Use public, supported Apple APIs only. Direct access to the Photos database is prohibited.
- Keep analysis local and read-only. A recommendation is not authorization to act.
- Keep Photos write operations in a separate adapter and use case. Require a clear, per-action user confirmation before any destructive change.
- Do not log filenames, identifiers, captions, locations, image bytes, or other personal photo data.
- Make analysis results reproducible where practical. Record the algorithm version and distinguish confidence from severity.
- Add migration and recovery behavior for persistent schema changes.
- Keep accessibility, keyboard use, and error states in mind when changing the UI.

## Tests and validation

Useful checks include:

```sh
swift build
swift test
```

Tests must not open the contributor's Photos library or modify real photos. Provide synthetic fixtures with known characteristics and test both positive and negative cases. A test failure must not be hidden with a skip unless the reason is documented and reviewed.

## AI assistance and authorship

Disclose material AI assistance in the pull request: name the tool and summarize what it contributed. Review and verify generated code and documentation before submission. Do not include generated content copied from sources with incompatible licenses.

By submitting a contribution, you confirm that you have the right to contribute it under GPL-3.0-or-later.
