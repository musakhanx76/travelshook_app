# PRD: Travelshook App

**What and why.** How it is built lives in [ARCHITECTURE.md](ARCHITECTURE.md).

| | |
|---|---|
| Status | Draft 2, for review |
| Last updated | 24 Dec 2026 |
| Markers | `[CONFIRM]` needs an answer from a person. `A1` to `A9` are the expectations listed in [ARCHITECTURE.md, section 9](ARCHITECTURE.md#9-what-the-app-expects-from-the-api). |

---

# Part 1. Product definition

## 1.1 Problem

After booking a trip, customers want quick answers to basic questions: is my booking confirmed, which hotel, what do I still owe? The app puts those answers in one place. A returning customer can see several bookings together, each with its own `refNumber`.

## 1.2 Target users

| User | Situation | Needs |
|---|---|---|
| **Verified customer** (primary) | Has a confirmed email and at least one booking | See the current booking and its status without contacting staff |
| **Repeat traveller** (primary) | Has older bookings, possibly under a different email or phone number | See old and new trips in one list |
| **New customer, no booking yet** (secondary) | Interested in a trip. May have no account | An enquiry form like the website's, and a way to contact Travelshook |

Staff are not users of this app. They keep using the CRM.

## 1.3 Main outcome

> A verified customer opens the app and, within a few seconds, sees every Travelshook booking that belongs to them, and nothing that belongs to anyone else.

How we will know it works:

| Measure | Target for v1 |
|---|---|
| Customers seeing another person's booking | 0, always |
| Bookings shown match the CRM, on an agreed test set | 100% |
| Cold start to visible bookings, on a mid-range Android phone over 4G | Under 3 seconds `[CONFIRM]` |

## 1.4 MVP scope (v1)

| # | Feature | Done when |
|---|---|---|
| 1 | **Login after email confirmation** | A verified customer can log in. An unverified customer gets a "confirm your email" screen with a resend button, not a generic error. |
| 2 | **Session handling** | The customer stays logged in between launches. An expired session is renewed silently or ends at the login screen with a short explanation. Logout removes the token and all cached customer data. |
| 3 | **`refNumber` lookup** | A logged-in customer can enter a reference to find an older booking. The server decides whether it is theirs. |
| 4 | **Record merge** | Bookings from the account and from a lookup appear once each, in one list, with no duplicates. |
| 5 | **Dashboard** | Two groups, **New** and **Recent** (definition: A6), each card showing reference, destination or package, dates, status and price. |
| 6 | **Booking detail** | Read-only view of one booking. Passport numbers are masked by the server or not sent at all. |
| 7 | **All screen states** | Every data screen handles loading, empty, error, offline, 401 and unverified. |
| 8 | **Enquiry forms: Umrah, holiday and flight** | Anyone can fill in the same details as on the website, without logging in, and edit or discard them before sending. The enquiry reaches the same team as the website's. The "received" message appears only when the server has accepted it. Logged-in customers also see an "Enquiry submitted" card. |

**Price rule.** A missing price shows as "Price to be confirmed", never "£0.00".

## 1.5 Out of v1

| Not in v1 | Why |
|---|---|
| Anything in the website or admin repository | Separate repository. This project does not read, reference or edit it |
| A new backend or database | The CRM is the source of truth. See ADR-002 |
| CRM schema changes assumed by the app | We ask first. We never build on a field nobody has confirmed |
| Creating or editing bookings, payments, cancellations | Bookings are read-only in v1. Sending an enquiry is the only thing the app submits, apart from login and reference lookup |
| Account registration inside the app | Keeps v1 small |
| Package, flight and blog catalogue | See the note below |
| Push notifications, chat, offline documents, multiple languages | Good later candidates, not needed for the main outcome |
| iOS release | Can be coded for, but not built on Windows. Decide after the Android version works |

**Catalogue note `[CONFIRM]`.** The app is meant to end up with the same features as the website. The catalogue needs its own API, so this draft puts it in v1.1, on `feat/packages`. The top destination form ("Book Your Journey") goes with it, because it opens from a destination page.

---

# Part 2. Technical feasibility

Checked on 24 Dec 2026.

## 2.1 Stack check

Tested in fresh projects on 24 Dec 2026. The whole list installs together on Flutter 3.50.4. The five main packages and `material_ui` also pass on Flutter 3.47.9 (Dart 3.13.7), which matches the development machine.

| Package | Version | Job |
|---|---|---|
| `flutter_riverpod` | 3.5.0 | State and dependency injection |
| `dio` | 5.11.1 | HTTP |
| `flutter_secure_storage` | 11.2.0 | Token storage |
| `shadcn_ui` | 0.61.2 | UI components and theme (`ShadThemeData`) |
| `lucide_icons_flutter` | 4.0.5 | Icons (`LucideIcons`) |
| `material_ui` | 1.14.0 | Layout widgets such as `Scaffold`. `shadcn_ui` is built on it |
| `go_router` | 18.2.1 | Navigation and login redirects. Proposed (ADR-007), added in TASK-006 if approved |
| `intl` | 0.20.3 | Dates and currency. Added when first needed |
| `mocktail` | 1.0.5 | Test doubles. Added when first needed |

Three things will surprise you if you follow older tutorials:

- **Riverpod 3 retries failed providers by itself**, [up to 10 times](https://riverpod.dev/docs/concepts2/retry). Without a rule of our own, a 401 or 404 would be requested again and again. See ARCHITECTURE section 5.
- **`StateProvider` and `StateNotifierProvider` are now [legacy](https://riverpod.dev/docs/3.0_migration).** Use `Notifier` and `AsyncNotifier`.
- **Material widgets have moved.** Import `package:material_ui/material_ui.dart` where tutorials show `package:flutter/material.dart`. On Flutter 3.47 the old import still compiles, but inside `ShadApp` it ignores our theme and some widgets crash.

## 2.2 Authentication: Bearer token or cookie

| | Bearer token (recommended) | Cookie |
|---|---|---|
| How it works | Login returns a token in JSON. The app sends `Authorization: Bearer ...` | Server sets a cookie. The app needs a cookie jar to store and resend it |
| Fit with Flutter | Simple in Dio, kept in secure storage | Works, but needs an extra package and careful storage |
| CSRF | Not a concern, because nothing is attached automatically | Mostly a browser concern, but the server's CSRF rules may block the app |
| CORS | Does not apply to Android or iOS apps. It is a browser rule | Same. Only matters if we build Flutter Web |

**Expiry.** Ask for a short-lived access token plus a refresh token. The current OAuth security guidance, [RFC 9700](https://rfc-editor.org/rfc/rfc9700.html), says refresh tokens for apps like this must be rotated or tied to the device, and should expire after inactivity. If the API only issues one long-lived token, the app still works. The customer logs in again when it expires.

## 2.3 Messy data the app must absorb

These are defensive rules. Real data often looks like this, whatever system it comes from.

| Case | Example | Handling |
|---|---|---|
| `_id` may be a string or an object | `"66f..."` or `{"$oid": "66f..."}` | Normalizer accepts both and outputs a string |
| Missing field, `null` and empty string all occur | No `hotel`, `hotel: null`, `hotel: ""` | All become "not available" |
| Mixed types between old and new documents | `price: 1200`, `price: "1,200"` | Parse safely. If unreadable, treat as unknown, never as 0 |
| Dates in several shapes | ISO string, `{"$date": ...}`, `"12/01/2027"` | Agree one format. Never guess day and month order |
| Naming drift | `refNumber`, `refNo`, `ref_number` | Mapped in one place only |
| Same booking, different values | Old hotel in one record, new hotel in another | Merge rules in ARCHITECTURE section 7 |

## 2.4 Services and hosting

v1 needs no third-party service. Crash reporting would help before launch, but it sends data to another company, so decide it then and strip personal data first.

The app has nothing to host. It needs three things from the API: HTTPS with a valid certificate, a test copy with fake data, and a stable base URL.

## 2.5 Platform notes

- **Android target version.** Google Play requires [API 36 for new apps](https://developer.android.com/google/play/requirements/target-sdk). Flutter 3.47.9 and 3.50.4 already target 36 by default.
- **App ID.** The project keeps Flutter's placeholder ID until the release phase (ADR-011). Google Play does not accept `com.example`, so it must change before the first upload.
