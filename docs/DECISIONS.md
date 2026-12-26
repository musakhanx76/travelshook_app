# Decisions

Permanent record of architectural decisions (ADRs).

- **Accepted** decisions are followed without debate. To change one, add a new ADR that replaces it. Do not rewrite the old one.
- **Proposed** decisions are recommendations waiting for a yes.
- Current status and to-dos belong in [MEMORY.md](MEMORY.md), not here.

| ID | Decision | Status |
|---|---|---|
| ADR-001 | Flutter, Riverpod and Dio | Accepted |
| ADR-002 | No separate backend database | Accepted |
| ADR-003 | Separate repository from the website | Accepted |
| ADR-004 | Mock-first behind repository interfaces | Accepted |
| ADR-005 | Bearer token in secure storage | Proposed |
| ADR-006 | The server links people, the app only combines lists | Proposed |
| ADR-007 | `go_router` for navigation, no code generation in v1 | Proposed |
| ADR-008 | Our own retry rule replaces Riverpod's default | Proposed |
| ADR-009 | The app sends enquiries, like the website | Accepted |
| ADR-010 | `shadcn_ui` and `lucide_icons_flutter` for the interface | Accepted |
| ADR-011 | The app ID is chosen in the release phase | Accepted |
| ADR-012 | Public repository on a personal GitHub account | Accepted |

---

## ADR-001: Flutter, Riverpod and Dio

**Accepted, 24 Dec 2026**

**Context.** The app needs one codebase for mobile, shared login state, and an easy swap from mock to live data.

**Decision.** Flutter for the app, `flutter_riverpod` for state from the first prototype, and Dio for HTTP. Widgets never call Dio directly.

**Consequences.** Loading, data and error come as one `AsyncValue`. Mock and live repositories are swapped in one provider. We use the current `Notifier` and `AsyncNotifier` classes, so tutorials using `StateNotifier` need translating.

## ADR-002: No separate backend database

**Accepted, 24 Dec 2026**

**Context.** Bookings already live behind the CRM API.

**Decision.** This project creates no backend and no database. The app stores login tokens in secure storage and keeps only a minimal cache.

**Consequences.** There is one source of truth and no syncing. The app depends on the CRM being available. Missing data is raised with the backend owner, not worked around here.

## ADR-003: Separate repository from the website

**Accepted, 24 Dec 2026**

**Context.** The website and admin live in their own repository.

**Decision.** The app has its own repository. We do not reference, assume access to, modify, merge or copy code from the website repository. The only link between the two is an HTTP API.

**Consequences.** Each side releases on its own schedule. API changes must be agreed, because neither side sees the other's code change.

## ADR-004: Mock-first behind repository interfaces

**Accepted, 24 Dec 2026**

**Context.** The CRM API contract is not confirmed.

**Decision.** Each feature starts with an interface and a mock repository using fake data. The live version comes after the contract is agreed.

**Consequences.** Screens can be built now. Mocks must include the unpleasant cases such as nulls, errors, 401 and unverified, or the live API will surprise us. Release builds must refuse to run with mocks on.

## ADR-005: Bearer token in secure storage

**Proposed. Depends on A2**

**Context.** The CRM may offer a token, a cookie or both.

**Decision.** Use an `Authorization: Bearer` header, with tokens in `flutter_secure_storage`.

**Alternatives.** A cookie jar works, but adds a package and its own storage to secure.

**Consequences.** The backend must return the token in JSON. If it cannot, a new ADR covers cookies.

## ADR-006: The server links people, the app only combines lists

**Proposed. Depends on A4 and A5**

**Context.** Repeat travellers may have older records under another email. Matching them wrongly would show one customer another's trip.

**Decision.** Only the server or staff may decide that two traveller records are the same person. The app only removes duplicates from lists the server has already approved.

**Consequences.** If the CRM has no safe linking, `refNumber` lookup waits. Until then customers contact staff.

## ADR-007: `go_router`, and no code generation in v1

**Proposed**

**Context.** The app needs login redirects and possibly links from email. The developer is also learning Riverpod.

**Decision.** Use `go_router`. Write providers, models and normalizers by hand, without `riverpod_generator`, `freezed` or `json_serializable`.

**Consequences.** There is a little more typing, no build step, and every line can be read and explained. The normalizers need custom logic anyway. Revisit if models become numerous.

## ADR-008: Our own retry rule replaces Riverpod's default

**Proposed**

**Context.** Riverpod 3 retries any provider that throws an `Exception`, up to 10 times, including 401 and 404.

**Decision.** Set one retry rule on `ProviderScope`: at most 2 retries, only for offline, timeout and 5xx failures.

**Consequences.** Permanent errors appear at once, and a struggling server is not flooded.

## ADR-009: The app sends enquiries, like the website

**Accepted, 24 Dec 2026**

**Context.** Customers already use their phones to send enquiries through the website. An app without this would be a step back for them.

**Decision.** The app has the website's Umrah, holiday and flight enquiry forms. They work without login and reach the same team as the website's. Bookings stay read-only.

**Alternatives.** Saving drafts on the phone without sending them was considered and rejected, because the team would never see them.

**Consequences.** The app talks to two APIs: the CRM for bookings, and the website's enquiry service (A9). Emails go through the server, never from the app. The request format is agreed as a contract. The app never resends an enquiry by itself, to avoid duplicates.

## ADR-010: `shadcn_ui` and `lucide_icons_flutter` for the interface

**Accepted, 24 Dec 2026**

**Context.** The app needs a consistent look without designing every component.

**Decision.** Build screens from `shadcn_ui` components, themed through `ShadThemeData`, with `LucideIcons` for icons. The app root is `ShadApp`.

**Alternatives.** Material widgets alone. They are still available for layout, for example `Scaffold`, but only from the `material_ui` package that `shadcn_ui` itself uses.

**Consequences.** All colours and text styles come from one theme file. `package:flutter/material.dart` is never imported, because its widgets do not see the `ShadApp` theme and some crash. Short messages use `ShadToaster`, because `ShadApp` does not provide what `SnackBar` needs. `shadcn_ui` is before version 1.0, so an upgrade can break things. Upgrade it in its own branch, and read its changelog first.

## ADR-011: The app ID is chosen in the release phase

**Accepted, 24 Dec 2026**

**Context.** The final ID (`uk.co.travelshook` or `uk.co.travelshook.app`) and the store registration need answers from outside the team. Features do not depend on them.

**Decision.** Keep Flutter's placeholder ID, `com.example.travelshook_app`, and all platform folders as they are. Choose the ID in TASK-012.

**Consequences.** Feature work is not blocked. The ID must change before the first store upload, because Google Play does not accept `com.example`, and it cannot change after publishing. By then the platform folders will have been edited, so change the ID in place instead of recreating them. Until then, avoid services that are registered against the ID, such as Firebase, Google sign-in and app links. After the change, test phones treat it as a new app, so uninstall the old one.

## ADR-012: Public repository on a personal GitHub account

**Accepted, 24 Dec 2026**

**Context.** The code is hosted on the developer's personal GitHub account, and anyone can read it.

**Decision.** The repository is public. It never contains API keys, tokens, signing keys, `.env` files, customer data, or company credentials and addresses. Company details live in `private/`, which Git ignores.

**Alternatives.** A private repository under the company's account was the earlier plan.

**Consequences.** Everything committed must be treated as published forever, because copies survive a later delete. Endpoint paths come from build settings, not source. Request and response field names will be visible once the live repositories are written, so agree that with the backend owner before TASK-011. `private/` has no backup on GitHub, so keep a second copy.

---

## Template

```
## ADR-000: Title

**Proposed / Accepted / Replaced by ADR-000, date**

**Context.** What forces the choice?
**Decision.** What are we doing?
**Alternatives.** What else was considered?
**Consequences.** What gets easier, and what gets harder?
```
