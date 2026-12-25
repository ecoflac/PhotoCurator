# Product definition

## Product goal

PhotoCurator helps people safely review large macOS photo libraries and find material that may need attention. It reduces repetitive scanning while leaving every decision about removal or modification with the person who owns the library.

## Primary user

A Mac user with a large Apple Photos library who wants to find quality problems, redundant shots, screenshots, and other review candidates without uploading personal media or risking automatic cleanup.

## User outcomes

- Find likely blurry or motion-blurred photos and understand why they were flagged.
- Find byte-identical originals and visually similar photos as distinct categories.
- Review burst-like groups and compare members side by side.
- See a transparent best-shot recommendation with contributing signals.
- Find screenshots and other configured categories.
- Make deliberate, reversible-as-possible cleanup decisions from an explicit review surface.

## Non-negotiable product requirements

1. Image analysis runs on-device by default. No remote image processing, analytics, or content upload.
2. Apple Photos access uses public supported APIs only.
3. Scanning and analysis are read-only.
4. No automatic deletion, auto-selection for deletion, or silent Photos mutation.
5. Recommendations include enough context to review uncertainty and avoid treating a score as certainty.
6. User authorization is requested only when the feature needs it.
7. Cancel, error, unavailable original, and stale asset states are visible and do not imply successful cleanup.

## First-release scope proposal

The first useful release should focus on a small, measurable set of read-only tasks:

- Read-only enumeration of an Apple Photos library after explicit authorization.
- Exact duplicate detection with clearly defined byte/resource semantics.
- A first conservative blur signal with explanation and threshold calibration.
- A reviewable similar-shot grouping flow with no automatic action.
- Local persistent cache with migration and reset behavior.
- Synthetic data tests, accessibility support, and a signed/notarized distribution path.

Screenshot classification, elaborate ranking, folder sources, and any Photos write operation should follow only after the first scan/review flow is reliable.

## User journey

1. **Understand access:** explain what will be read and where derived data is stored.
2. **Authorize:** ask for read access only when the user starts a scan.
3. **Scan:** show progress, cancellation, partial errors, and the active library/source.
4. **Review:** present grouped findings with visible reasons, confidence, and comparison controls.
5. **Decide:** let the user dismiss, keep, or mark a candidate for later action.
6. **Act (future):** show the exact proposed change, revalidate targets, ask for a specific confirmation, and report each result.

At every stage the user can stop. No selection made by an algorithm is equivalent to consent.

## Terminology

- **Exact duplicate:** identical bytes of the explicitly selected resource representation. Matching rendered pixels alone is not enough to call originals exact duplicates.
- **Similar photo:** distinct assets that share visual characteristics; a similarity group can contain false positives.
- **Burst-like group:** a heuristic grouping of temporally close or visually related shots; it is not guaranteed to match Photos burst metadata.
- **Finding:** a measured, versioned observation about one asset.
- **Recommendation:** a user-facing interpretation of findings, not a fact or command.
- **Review decision:** a person's choice about a candidate.
- **Action plan:** a concrete list of Photos changes created only after user intent and confirmation.

## Success measures

Do not optimize for the raw count of flagged or “deleted” items. Candidate measures for a later release include:

- Precision and recall on documented synthetic/consented evaluation sets, reported separately by category.
- Percentage of findings with a clear explanation and confidence information.
- Scan completion, cancellation responsiveness, and peak memory across synthetic library sizes.
- Accessibility completion for the primary review path.
- Zero unintended Photos mutations in tests and manual safety review.

No accuracy claims should be published without a documented evaluation set, method, and limits.

## Roadmap outline

1. **Foundation:** repository rules, SwiftUI shell, CI, docs, privacy constraints. Current phase.
2. **Read-only library access:** authorization and asset enumeration behind a mockable adapter.
3. **Local indexing:** bounded image requests, cancellation, minimal SQLite cache, migrations.
4. **First analysis:** exact-duplicate semantics and a conservative explainable blur signal.
5. **Review UX:** group comparison, confidence/explanations, user decisions, accessibility.
6. **Expanded categories:** similar shots, burst heuristics, screenshot classification, ranking after evaluation.
7. **Optional confirmed actions:** only after a separate safety design, explicit product review, and extensive tests.
8. **Distribution:** signing, notarization, updates, support, and release process.

These are sequencing suggestions, not commitments. Track implementation issues in GitHub and update this document when priorities change.
