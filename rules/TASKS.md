# Tasks

## The loop

```
Pick the next task ─> Agree the plan ─> Implement ─> Test ─> Review ─> Mark complete
                                            ^                   │
                                            └── needs changes ──┘
```

| Step | What happens | Finished when |
|---|---|---|
| **Pick** | Take the first task that is ready. Create its branch | MEMORY.md names it as current |
| **Agree** | List the files to change and any assumptions used | The person says yes |
| **Implement** | Small commits, only this task | Acceptance points are met |
| **Test** | Run the tests listed for the task | Results shown, not just claimed |
| **Review** | Person reads the diff and the walkthrough, and asks questions. For a screen, also run an Unbland audit and compare emulator screenshots with the Mobbin references | Person can explain the main idea |
| **Complete** | Merge, tick it here, update MEMORY.md | `main` works |

Only one task is in progress at a time. If a task grows, split it.

**Status:** `Next`, `Ready`, `Started`, `In progress`, `Blocked`, `Done`

## Overview

| Task | Title | Branch | Depends on | Status |
|---|---|---|---|---|
| **001** | Repository, docs and rules | `main` | | **In progress** |
| 002 | Flutter project and tooling | `chore/flutter-tooling` | 001 | Started |
| 003 | Theme and shared screen states | `feat/design-system` | 002 | Started |
| 014 | Home landing page, on mocks | `feat/home-landing` | 002 | Done |
| 004 | Booking model, interface and mock data | `feat/bookings-domain` | 002 | Ready |
| 005 | Normalizers | `feat/bookings-normalizer` | 004 | Ready |
| 006 | Session, login and unverified screens, on mocks | `feat/auth-login` | 003 | **In progress** |
| 007 | Merge layer | `feat/bookings-ref-merge` | 004, A6 | Ready |
| 008 | Dashboard and booking detail, on mocks | `feat/dashboard` | 003, 006, 007 | Ready |
| 009 | `refNumber` lookup, on mocks | `feat/bookings-ref-lookup` | 007, 008 | Ready |
| 013 | Enquiry forms, on mocks | `feat/enquiry` | 003 | Ready |
| 010 | Dio client, errors, refresh and retry rule | `feat/network-client` | 006 | Ready |
| 011 | Connect the live CRM API | `feat/live-api` | 005, 009, 010, **API contract** | **Blocked** |
| 012 | Release preparation | `chore/release-v1` | 011, 013 | Blocked |
| Later | Package catalogue, with "Enquire about this package" | `feat/packages` | Catalogue API | Not scheduled |

---

## TASK-001: Repository, docs and rules

**Goal.** A clean public repository on GitHub, with nothing internal in it or in its history.

**Why the history is restarted.** Early commits held internal notes. Pushing `main` would publish those commits too, even though the files have been cleaned since. So the first push is one new commit, and the old history is kept in a file outside the repository.

The step-by-step commands were given with the public docs. The result should pass these checks:

**Acceptance**

- [x] `docs/` has 7 files, `rules/` has 2, plus `.env.example`, `.gitignore` and `CLAUDE.md`
- [ ] `.env` and `private/` are ignored
- [ ] `git log --oneline --all` shows one commit before the first push
- [ ] Both checks in SECURITY section 8 print nothing
- [ ] Commits use a GitHub `noreply` email address
- [ ] The GitHub repository shows no `private/` folder and no `.env`
- [ ] The API questions have been sent to the backend owner

---

## TASK-002: Flutter project and tooling

**Goal.** An empty app with the right packages, which runs on the emulator and passes the quality gate.

The app ID and the platform folders stay as Flutter created them. The final ID is chosen in TASK-012 (ADR-011).

**Material import.** `shadcn_ui` is built on the separate `material_ui` package. Flutter 3.47 still has its own older copy of the same widgets, and the two do not recognise each other. With the old import inside `ShadApp`, our colours are ignored, and `TextField` and the app bar's back button crash. So every file uses:

```dart
import 'package:material_ui/material_ui.dart';
```

**Quality gate**

```
dart format .
flutter analyze
flutter test
```

**Acceptance**

- [x] The five packages and `material_ui` are in `pubspec.yaml`, and `pubspec.lock` is committed
- [x] No file imports `package:flutter/material.dart`
- [ ] `allowBackup` and `INTERNET` are set as in SECURITY section 4
- [ ] `.env` is copied again from `.env.example`, which now has separate enquiry paths
- [ ] The app reads `.env` through `--dart-define-from-file=.env`, with a VS Code launch setting for it
- [ ] `dart format .`, `flutter analyze` and `flutter test` are clean, and the app opens on the emulator

## TASK-003: Theme and shared screen states

- [x] DESIGN tokens are in one theme file, as a light and a dark `ShadThemeData`, with `ShadApp` at the root
- [ ] Shared loading, empty, error and offline views, with widget tests
- [ ] Nothing breaks at 200% text size

## TASK-014: Home landing page

Numbered 014 because it was added later. It comes before the other screens.

- [x] Sections, states and motion as in DESIGN section 6
- [x] Mock content behind `HomeRepository`, each item with a `slug`
- [x] Taps report a `HomeLink`. No detail pages, login or live API
- [x] Bottom bar with placeholder tabs, the menu, and the hero carousel
- [x] Package builder with an itemised total. "Send inquiry" hands over a draft and sends nothing
- [ ] Company confirms transport names and how each price is charged
- [ ] Company approves the price, ATOL and FCDO notes, then the draft switch is removed
- [x] Widget tests for every state, search, links, large text and tap targets
- [ ] Checked on the Android emulator
- [x] Person has reviewed it

## TASK-004: Booking model, interface and mock data

- [ ] `Booking` model, where price, dates and hotel may be null
- [ ] `BookingRepository` interface and a mock version
- [ ] Fake data covers: normal, no price, no dates, unknown status, past trip, duplicate, empty list
- [ ] The mock can also produce slow, offline, 401 and unverified responses

## TASK-005: Normalizers

- [ ] All rules in ARCHITECTURE section 6
- [ ] Tests NRM-01 to NRM-08, except the parts that need a screen

## TASK-006: Session, login and unverified screens

- [x] `sessionProvider` with signed out, unverified and signed in
- [x] Sign in screen with the badge animation, Confirm your email screen, and Sign out in the menu
- [x] Tests AUTH-01 to AUTH-05, AUTH-07, AUTH-09 and AUTH-10 on mocks, as far as they go without a dashboard or a stored token
- [ ] Checked on the Android emulator, also with "Remove animations" switched on
- [ ] Moved to TASK-008, with the dashboard: the router redirects by session state

Made-up accounts are listed in `mock_auth_repository.dart`. Start with `--dart-define=AUTH_MOCK=expired` to see a session that has ended.

## TASK-007: Merge layer

- [ ] Pure function following ARCHITECTURE section 7
- [ ] Unit tests MRG-02 to MRG-13

## TASK-008: Dashboard and booking detail

- [ ] New and Recent groups, booking card and detail screen
- [ ] Every state in DESIGN section 7
- [ ] Widget parts of NRM-02, NRM-05, NRM-06 and MRG-13

## TASK-009: `refNumber` lookup

- [ ] Lookup form and results on mocks
- [ ] Tests MRG-01 and MRG-14

## TASK-013: Enquiry forms

Numbered 013 because it was added later. It comes before TASK-010.

- [ ] Umrah, holiday and flight forms with the fields in ARCHITECTURE section 11, reachable with or without login
- [ ] "Enquiry submitted" card for logged-in customers
- [ ] Every state in the DESIGN section 6 enquiry table, sending to a mock
- [ ] Tests ENQ-01 to ENQ-11 and ENQ-13 to ENQ-18 on mocks

## TASK-010: Dio client

- [ ] Auth interceptor, `AppFailure` mapping, single refresh, retry rule
- [ ] Unit tests ACC-01 to ACC-06

## TASK-011: Connect the live CRM API

**Blocked** until the API contract is agreed (ARCHITECTURE section 10).

- [ ] Endpoint paths come from build settings, not source
- [ ] The backend owner agrees that field names may appear in public code

- [ ] Live repositories pass the same tests as the mocks, using sample responses from the backend owner
- [ ] Normalizers updated for the real field names
- [ ] Enquiries reach staff from the app
- [ ] Every Server and Staging test in TEST_PLAN passes

## TASK-012: Release preparation

- [ ] Final app ID chosen and confirmed: `uk.co.travelshook` or `uk.co.travelshook.app`
- [ ] Android: `applicationId` changed in `android/app/build.gradle.kts`. `namespace` can stay as it is
- [ ] iOS, if it goes ahead: `PRODUCT_BUNDLE_IDENTIFIER` changed in the Xcode project
- [ ] Store registration done
- [ ] TEST_PLAN section 9 and SECURITY section 10 are complete

---

## New task template

```
## TASK-000: Title

**Goal.** One sentence.
**Branch.** feat/name
**Depends on.** Tasks and assumptions
**Files expected to change.**
**Acceptance**
- [ ]
**Tests.** IDs from TEST_PLAN
```
