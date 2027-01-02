# Memory

**Current state of the project.** Update it at the end of every task. Permanent decisions go in [DECISIONS.md](DECISIONS.md).

_Last updated: 2 Jan 2027_

## Status

| | |
|---|---|
| Phase | Screens on mock data. Home is done, and signing in is being reviewed |
| Current task | **TASK-006**: Sign in, Confirm your email and Sign out, on `feat/auth-login`. Not yet confirmed on the Android emulator |
| Blocked | Live API work (TASK-011), until the API contract is agreed |

## Tech stack and environment

| Area | Choice |
|---|---|
| Mobile framework | Flutter (Dart). Development machine has Dart 3.13.7, which is Flutter 3.47.8 or 3.47.9 |
| State management | Riverpod (`flutter_riverpod` 3.5.0), for prototype and production |
| Networking | Dio 5.11.1, behind repositories and normalizers. No API calls inside widgets |
| Interface | `shadcn_ui` 0.61.2 and `lucide_icons_flutter` 4.0.5, with `material_ui` 1.14.0 for layout (ADR-010) |
| Local storage | Secure token storage (`flutter_secure_storage` 11.2.0) plus minimal cache. **No separate backend database** |
| Backend and source of truth | Existing CRM API, HTTPS only |
| Development machine | Windows, Command Prompt, VS Code, Git and GitHub, Android Emulator |
| Prototype strategy | Mock-first behind Riverpod-injected repository interfaces |

## Boundaries

- The website and admin are a separate repository. Do not reference, assume access to, or modify it.
- Bookings are read-only in v1. Enquiries are the only thing the app submits, apart from login and reference lookup (ADR-009).
- Fake or masked data only.
- This repository is public. Company details go in `private/`, which Git ignores (ADR-012).

## Completed

- 24 Dec 2026: product definition, research, architecture, starter docs and rules drafted.
- 24 Dec 2026: local repository created with docs, rules, `CLAUDE.md` and the Flutter scaffold.
- 24 Dec 2026: five main packages and `material_ui` added, with the import changed. `flutter analyze` and `flutter test` are clean.
- 26 Dec 2026: Home landing page on mock data, with the theme and fonts it needs. Taps report a typed `HomeLink` and show a placeholder message.
- 26 Dec 2026: bottom bar with placeholder tabs, hero carousel and press feedback added to Home. Unapproved legal wording is hidden by default.
- 26 Dec 2026: Bookings replaces Deals in the bottom bar, and Deals moves to a new menu. Package builder added, with an itemised total. It hands over a `PackageInquiryDraft` and sends nothing.
- 2 Jan 2027: Home merged into `main`.
- 2 Jan 2027: Sign in, Confirm your email and Sign out on made-up accounts. A real session replaces the `MOCK_SIGNED_IN` switch. Nothing is saved on the phone, so a restart signs out. Flutter's own `Navigator` is enough for now. The router comes with the dashboard.

## Known issues

| Issue | Status |
|---|---|
| A missing price must not show as £0.00 | The app shows "Price to be confirmed" |
| App ID is still the placeholder `com.example.travelshook_app` | Deliberate. Decided in TASK-012 (ADR-011) |
| Not decided: is sign-up in v1, and does the dashboard show payments? | `CLAUDE.md` branch examples mention both. The PRD leaves them out |

Backend questions and issues are in `private/BACKEND.md`.

## Open expectations

A1 to A9 in [ARCHITECTURE.md section 9](ARCHITECTURE.md#9-what-the-app-expects-from-the-api).

## To confirm with the company

- Transport and extra names in the package builder (`mock_package_catalogue.dart`), and which prices are per person, per room or per booking.
- How the builder fits with the three enquiry forms in ARCHITECTURE section 11. It is not one of them yet.

## Next step

Review Sign in and merge `feat/auth-login` into `main`, then choose the next screen. Still open from setup: send the first six contract questions and complete TASK-002.
