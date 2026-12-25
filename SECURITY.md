# Security policy

## Supported versions

During pre-release development, the `develop` branch is the active development target. The latest release on `main` is supported once releases are published. There are no released versions yet.

## Report a vulnerability privately

Do not publish exploitable details, private photos, library files, or personal metadata in a public issue or pull request.

1. Use GitHub Private Vulnerability Reporting for this repository if it is enabled.
2. If private reporting is unavailable, contact a maintainer through the contact information on the GitHub profile. Do not include actual photo-library data.
3. Include the affected commit or version, impact, prerequisites, and a safe reproduction using synthetic data.

Maintainers will acknowledge the report, assess impact, coordinate a fix, and agree on a disclosure timeline with the reporter. Please avoid public disclosure until a fix or coordinated disclosure date is agreed.

## Security design goals

- Analyze locally and avoid network transmission of user content.
- Use public Photos APIs and least-privilege authorization.
- Keep scanning read-only and separate from any future Photos write adapter.
- Require explicit human confirmation for each destructive operation.
- Do not put image content, sensitive metadata, credentials, or full asset identifiers in logs or crash reports.
- Use synthetic fixtures for security tests and reproductions.

For architectural details, see the threat model in `docs/ARCHITECTURE.md`.
