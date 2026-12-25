# Architecture

This document describes the intended architecture and records decisions that affect future implementation. The current repository is a SwiftUI dashboard foundation; most analysis, Photos, persistence, and review components described here are planned and do not yet exist.

## Goals

- Run all photo analysis on the user's Mac.
- Support large libraries without loading every original image into memory.
- Make findings explainable and independently testable.
- Keep analysis read-only and structurally separate from Photos mutations.
- Use Apple's supported Photos, Vision, and Core Image APIs.
- Persist only the minimum rebuildable metadata needed for incremental scans.

## Non-goals

- Reimplementing an image editor or full photo-management library.
- Uploading photos, thumbnails, embeddings, hashes, or metadata to a service.
- Automatically choosing or deleting photos without human review.
- Reading or writing undocumented Photos database files.
- Treating similarity or quality scores as ground truth.

## Current implementation

- Swift Package Manager manifest targeting macOS 14 and Swift tools 6.0.
- `PhotoCurator` executable with a SwiftUI dashboard and navigation placeholders.
- One XCTest target containing a basic view-construction test.
- No Photos authorization, library enumeration, image analysis, SQLite store, or Photos write capability.

The current minimum deployment target is provisional. The project does not yet produce a signed `.app` bundle.

## Dependency direction

```mermaid
flowchart LR
  UI[SwiftUI App] --> UseCases[Application Use Cases]
  UseCases --> Domain[Domain Models and Policies]
  UseCases --> Analysis[Analysis Interfaces]
  UseCases --> Store[Persistence Interfaces]
  Analysis --> PhotosRead[Photos Read Adapter]
  Analysis --> Vision[Vision and Core Image Adapters]
  Store --> SQLite[SQLite Adapter]
  Review[Human Review UI] --> ReviewPlan[Confirmed Action Plan]
  ReviewPlan --> PhotosWrite[Separate Photos Write Adapter]
  PhotosWrite -. no dependency from analysis .-> Analysis
```

The diagram is a target, not a claim about code already present. A later implementation can split SwiftPM targets when a real boundary needs independent compilation or testing. Avoid creating empty modules just to match the diagram.

## Responsibilities

### App and presentation

SwiftUI owns navigation, user-visible progress, accessibility, empty/error states, and human review. Views display application state and send explicit user intent to use cases. Views do not enumerate assets, compute scores, access SQLite, or call Photos mutation APIs.

### Application use cases

Use cases coordinate authorization state, scan lifecycle, bounded work scheduling, cancellation, progress, persistence, and result publication. Expose narrow protocols so tests can substitute in-memory fakes. A scan should be restartable and should not rely on a SwiftUI view remaining alive.

### Domain

Use plain Swift value types for stable concepts, independent of SwiftUI and Photos framework objects where practical:

- `AssetReference`: opaque Photos local identifier plus the library/source identity needed to detect stale references. Avoid persisting file paths as asset identity.
- `AnalysisRun`: run identifier, creation time, status, algorithm/schema versions, and counters.
- `Finding`: asset reference, finding kind, measured signals, confidence, severity, explanation, and algorithm version.
- `CandidateGroup`: exact duplicate or visually similar group with member references and grouping method.
- `ReviewDecision`: an explicit person's keep/review/action choice, distinct from a machine recommendation.
- `ConfirmedActionPlan`: a specific, time-bounded, user-confirmed list of intended Photos changes. Analysis must not construct or execute this plan.

Do not use a single generic score to hide the distinction between blur, similarity, screenshot classification, exposure, or user preference.

### Photos read adapter

Use `PHPhotoLibrary` and `PHAsset`/`PHAssetResource` APIs to request the minimum authorization and enumerate available assets. Request image data lazily through supported image or resource managers, with cancellation and explicit handling for iCloud-only originals, unavailable resources, edited assets, Live Photos, and videos.

The adapter exposes data needed for analysis but no mutation methods. Never inspect the Photos SQLite database, filesystem package layout, private framework symbols, or undocumented metadata.

### Analysis adapters

- **Exact duplicates:** hash the byte representation that the product explicitly defines as the comparison input. Distinguish identical original resources from identical rendered pixels; do not call two items exact duplicates just because their previews match.
- **Visual similarity and bursts:** use versioned perceptual features and/or temporal proximity. Treat thresholds as tunable heuristics; preserve group evidence and allow false positives to be reviewed.
- **Blur and focus:** combine documented, measured image signals and on-device Vision capabilities where appropriate. Separate motion blur, focus quality, and image resolution rather than presenting them as interchangeable.
- **Screenshots and categories:** use explicit supported metadata and classifiers. Return a category with confidence and evidence; never infer that a category makes an asset disposable.
- **Best-shot ranking:** keep signal weights and the reason for a recommendation inspectable. Do not label a result as objectively “best.”

Every algorithm needs an identifier/version and fixtures that cover both positive and negative cases. Do not persist a score without recording which algorithm produced it.

### Persistence adapter

Use SQLite behind repository protocols. Keep the initial schema small and versioned. Store only identifiers, timestamps, algorithm versions, and derived signals needed for incremental work. Do not store originals or thumbnails by default.

Candidate tables for a later design include `schema_migrations`, `analysis_runs`, `asset_snapshots`, `findings`, `candidate_groups`, and `review_decisions`. These names are proposals; define exact columns, keys, indexes, and retention rules before implementation.

The store must tolerate a missing, corrupt, or older cache by offering a safe rebuild path. Database migration tests should create temporary databases from previous schema versions. Cache deletion must never affect the Photos library.

### Review and Photos write adapter

The review UI presents exact target assets, the proposed operation, the reason, and any uncertainty. Confirmations should be specific to the displayed action, not a blanket setting.

Only a separate write use case may reach a Photos mutation adapter. It must:

1. Accept a `ConfirmedActionPlan`, not a scan result or a raw model score.
2. Revalidate each asset immediately before mutation and report items that are missing or changed.
3. Ask the user to confirm the concrete operation at the point it is executed.
4. Use supported `PHPhotoLibrary.performChanges` APIs and inspect completion/error results.
5. Report partial failures without silently retrying destructive operations.
6. Preserve an audit summary that does not expose unnecessary photo data.

No such write adapter exists today. Until it is implemented and reviewed, PhotoCurator cannot modify Photos.

## End-to-end data flow

```text
user starts scan
  -> request/read authorization status
  -> enumerate asset references
  -> fetch limited image data with bounded concurrency
  -> compute versioned local findings
  -> persist minimal derived state
  -> present groups and explanations
  -> collect explicit human review decisions
  -> (future, separate path) confirm and revalidate a specific action plan
  -> (future) perform supported Photos changes and report results
```

Cancellation must propagate across enumeration, image requests, analysis, and persistence. A cancelled or failed scan must not be mistaken for a complete scan. Avoid holding a library-wide array of image bytes.

## Concurrency and performance

- Keep UI state on `@MainActor` and image work off the main actor.
- Use structured concurrency and bounded task groups; do not create an unbounded task per asset.
- Respect Photos request cancellation and coalesce redundant requests.
- Prefer small previews or metadata for initial classification, then request originals only when needed.
- Measure throughput, peak memory, cancellation latency, and responsiveness using synthetic libraries of increasing size.
- Do not promise a specific library-size limit until measured on representative supported Macs.

## Privacy and threat model

### Assets to protect

Photos and videos, thumbnails, captions, faces, locations, timestamps, filenames, library membership, asset identifiers, hashes, and derived features can all reveal personal information.

### Trust boundaries and controls

- Apple Photos is an external system boundary; use its public authorization and data APIs.
- The local database is a cache, not a source of authority for asset existence or permission.
- Logs and crash reports are an exfiltration path; redact or avoid identifiers and metadata.
- A stale result must not authorize an action. Revalidate the exact asset before any future mutation.
- Model and classifier outputs are untrusted estimates and cannot cross the read/write boundary as authorization.
- GitHub issues, screenshots, and test fixtures are public by default; only synthetic photo material may be submitted.

### Privacy review checklist for new data

Document why each persisted field is needed, where it is stored, how long it remains, how it is cleared, and whether it can identify a person or location. Prefer not to collect it. Do not add analytics or remote services without an explicit product and privacy decision.

## Testing strategy

- **Domain unit tests:** grouping, thresholds, tie handling, stale references, and deterministic ranking with small synthetic values.
- **Analysis tests:** generated patterns or licensed synthetic fixtures with known blur, duplication, orientation, and category properties.
- **Adapter tests:** protocol fakes for Photos authorization, delayed/iCloud resources, cancellation, and errors; never open a contributor's library.
- **Persistence tests:** migrations, corruption recovery, cache invalidation, and data minimization using temporary SQLite files.
- **Application tests:** cancellation, partial failure, progress, and proof that analysis cannot invoke write operations.
- **UI tests:** navigation, accessibility labels, empty/error states, and confirmation clarity using synthetic data.
- **CI:** build and run XCTest on a GitHub-hosted macOS runner. Xcode-specific validation must use a supported full Xcode installation.

Tests should assert both what a component does and what it must never do. Destructive behavior must have explicit negative tests proving scans do not call write capabilities.

## Build and distribution decision

The foundation uses a SwiftPM executable because it builds with the currently available Swift toolchain and keeps the initial graph small. This does not yet solve distribution as a normal signed macOS application. Before public binaries are offered, decide and document:

- Xcode project versus a reproducible SwiftPM-to-app bundle process.
- Bundle identifier, signing identity, entitlements, sandboxing, and required usage strings.
- Notarization, update channel, release artifact integrity, and support policy.
- Accessibility and privacy disclosures appropriate to the final permissions.

## Decisions and open questions

| Topic | Current direction | Status |
| --- | --- | --- |
| Platform | Native macOS, provisional macOS 14 minimum | Revisit before first release |
| Source | Apple Photos first; folder sources remain undecided | Open |
| Analysis | Local Vision/Core Image plus testable Swift algorithms | Direction only; no analyzer yet |
| Persistence | SQLite metadata cache; no image bytes by default | Direction only; schema not designed |
| Deletion | No automatic deletion; future explicit review and confirmation | Invariant |
| Distribution | SwiftPM executable foundation | Temporary foundation choice |
| Third-party dependencies | Minimize and review each license/privacy impact | Invariant |

Before implementing a decision that could affect library identity, privacy, permissions, or destructive actions, open an issue or record a short decision note and obtain human review.

## Similar projects

An initial project scan found related work. These are references, not dependencies, and no code or assets were copied:

- [photocull](https://github.com/maciejjedrzejczyk/photocull) — macOS quality and duplicate review.
- [snapsift](https://github.com/CVERInc/snapsift) — near-duplicate and burst review for macOS/Photos.
- [PhotoSort](https://github.com/duartebarbosadev/PhotoSort) — cross-platform file-oriented culling and duplicate detection.
- [Photo-Curator](https://github.com/kotyzap/Photo-Curator) — local cross-platform sorting and ranking.
- [PhotoSweeper](https://overmacs.com/photosweeper/) — commercial exact and similar-photo review, including Apple Photos.

Validate project activity, licenses, and feature details again before making comparative claims or reusing anything.
