# Architecture

**How the app is built.** Product scope is in [PRD.md](PRD.md). Reasons for the big choices are in [DECISIONS.md](DECISIONS.md).

Sections 1 to 8 describe the design. Section 9 lists what the app expects from the API, section 10 covers the API contract, and section 11 describes the **enquiry forms**.

This repository is public. Company details such as real addresses, endpoint names and open questions are kept in `private/`, a folder Git ignores. See [SECURITY.md, section 8](SECURITY.md#8-public-repository).

---

## 1. The boundary

```
┌─────────────────────────────┐        HTTPS + JSON         ┌───────────────────────────┐
│  travelshook_app (this repo)│ ──────────────────────────> │  CRM API                  │
│  Flutter, Riverpod, Dio, UI │ <────────────────────────── │  owned by the backend     │
│  token + small cache only   │                             │  team                     │
└─────────────────────────────┘                             └───────────────────────────┘

   The website and its admin are a separate repo. This project does not read, reference or edit it.
```

- **Enquiries are the one exception to "CRM only".** They go over HTTPS to the website's enquiry service. See section 11.
- The app never connects to a database. It holds no database address or password.
- The server decides who may see what. The app only decides how to show it, because anyone can inspect or modify an app on their own phone.

## 2. Layers

```
Widget            shows a state, sends a tap
  │ watches
Riverpod provider holds the state (loading / data / error)
  │ calls
Repository        "give me this customer's bookings"   <── mock or live, chosen here
  │ uses
Dio client        sends HTTP, adds the token, turns failures into AppFailure
  │ raw JSON
Normalizer        turns messy CRM JSON into clean Dart models
```

If you know Django: the widget is the template, the provider is the view, the repository is the model manager, and the normalizer is the serializer.

| Layer | May | Must not |
|---|---|---|
| Widget | Read providers, show text, navigate. Built from `shadcn_ui` components and `LucideIcons` | Import Dio, parse JSON, see `_id`, or use raw colour values |
| Provider | Call repositories, hold state | Know URLs or JSON field names |
| Repository | Call Dio, call normalizers, return models | Return raw maps, or import Flutter UI |
| Normalizer | Handle nulls, types and naming | Make network calls, or invent values |

## 3. Planned `lib/` layout

`core/theme`, `core/format`, `features/home`, `features/shell` and `features/auth` exist. Later tasks create the rest.

```
lib/
├── main.dart                 start-up and ProviderScope
├── core/
│   ├── theme/                colours, text styles, spacing
│   ├── router/               routes and login redirects
│   ├── format/               money, dates
│   ├── config/               reads build-time settings
│   ├── network/              Dio provider, auth interceptor, AppFailure
│   ├── storage/              token store
│   └── widgets/              shared loading, empty and error views
└── features/
    ├── shell/                presentation/                   (bottom bar, tabs, menu)
    ├── home/                 data/  domain/  presentation/   (landing page, package builder)
    ├── auth/                 data/  domain/  presentation/
    ├── bookings/             data/  domain/  presentation/   (list, detail, lookup, merge)
    ├── enquiry/              data/  domain/  presentation/   (form and sending)
    └── packages/             v1.1
```

In each feature, `domain` holds models and the repository interface, `data` holds the mock and live repositories plus normalizers, and `presentation` holds providers and widgets.

## 4. Providers

| Provider | Type | Job |
|---|---|---|
| `appConfigProvider` | `Provider` | Base URL, environment, mock switch |
| `tokenStoreProvider` | `Provider` | Read, write and clear tokens |
| `dioProvider` | `Provider` | One configured Dio for the whole app |
| `authRepositoryProvider` | `Provider` | Returns the mock or live auth repository |
| `bookingRepositoryProvider` | `Provider` | Returns the mock or live booking repository |
| `sessionProvider` | `Notifier` | Signed out, unverified, or signed in. In memory for now. Becomes an `AsyncNotifier` when it has to read a stored token at start-up |
| `signInProvider` | `Notifier`, auto-dispose | What the sign-in form is doing. Ends when the form closes |
| `bookingsProvider` | `AsyncNotifier` | The merged list |
| `bookingDetailProvider` | `FutureProvider.family` | One booking by ID |
| `enquiryRepositoryProvider` | `Provider` | Returns the mock or live enquiry repository. Uses its own plain Dio, so the login token is never sent to the website |
| `enquiryFormProvider` | `Notifier` | What has been typed, and whether it is being edited, sending, sent or failed |

**Switching from mock to live** happens only in the three repository providers. No widget changes. Tests replace the same providers with `overrides`.

**Logout must clear data.** Every provider that holds customer data watches `sessionProvider`, so it rebuilds empty when the customer changes. Otherwise the next person to log in on the same phone could briefly see the previous person's bookings.

## 5. Networking and errors

### What the Dio client does

1. Sets the base URL and timeouts from config.
2. Adds `Authorization: Bearer <token>` to requests to our own API host only.
3. On a 401, tries one refresh, then repeats the original request once.
4. Converts every failure to an `AppFailure`, so widgets never see a `DioException`.

### The 401 flow

```
request ──> 401 ──> refresh token available?
                      ├─ no ──────────────────> clear session ──> login ("Please log in again")
                      └─ yes ──> refresh once
                                  ├─ worked ──> store new tokens ──> repeat request once
                                  ├─ rejected ─> clear session ──> login
                                  └─ no network ─> keep session ──> offline message
```

- If five requests get a 401 together, only one refresh runs and the others wait. With rotating refresh tokens, two refreshes at once can look like theft and log the customer out.
- The refresh call uses a separate, plain Dio, so it cannot trigger itself.
- Losing signal during a refresh must not log anyone out.

### Failure types

| `AppFailure` | Comes from | Customer sees | Auto-retry |
|---|---|---|---|
| `offline` | No connection | "You're offline" and Retry | Yes |
| `timeout` | Slow server | "This is taking too long" and Retry | Yes |
| `unauthorized` | 401 after a failed refresh | Login screen | No |
| `emailNotVerified` | 403 with a specific code (A3) | Confirm-your-email screen | No |
| `forbidden` | Other 403 | "You don't have access to this" | No |
| `notFound` | 404 | "We couldn't find that booking" | No |
| `invalidInput` | 400 or 422 | Message beside the field | No |
| `rateLimited` | 429 | "Too many attempts. Try again shortly" | No |
| `server` | 5xx | "Something went wrong on our side" and Retry | Yes |
| `badData` | Response cannot be understood | Same as `server` | No |

### Retry rule

Riverpod 3 retries any thrown `Exception` up to 10 times by default. We replace that with one rule on `ProviderScope`: at most 2 automatic retries, only for rows marked "Yes" above, and none for anything else.

**Sending an enquiry is never retried automatically.** After a timeout the app cannot know whether the server received it, so a silent retry could send it twice. The customer keeps what they typed and decides whether to send again.

## 6. Normalizers

One normalizer per model. It takes a raw JSON map and returns a clean model or throws `badData`.

| Clean field | Rule |
|---|---|
| `id` | From `_id`, string or `{"$oid"}`. Required |
| `refNumber` | Trimmed and upper-cased for comparing. The original is kept for display. If missing, the booking still shows, without a reference |
| `price` | Number and currency together, or `null`. Missing, empty or unreadable becomes `null`, never 0 |
| `departureDate`, `returnDate` | Calendar dates with no time zone conversion, so 12 January stays 12 January everywhere |
| `updatedAt` | A UTC moment, shown in local time |
| `status` | Known value, or `unknown`. A new CRM status must not crash the app |
| `passport` | Expected already masked (`*****1234`). If a full number arrives, discard it and treat it as a backend bug |

**One bad booking must not hide the good ones.** If one item in a list fails, skip it, count it, and show "1 booking couldn't be displayed. Please contact us."

## 7. Merge layer

A pure function with no network calls, so it is easy to test.

**Input:** bookings from the account, and any found through `refNumber` lookup.
**Output:** one list without duplicates, split into **New** and **Recent**.

Two different things are both called "merging". Keep them apart:

| | Who does it | Example |
|---|---|---|
| **Linking people** | The server, or staff in the CRM. Never the app | "This old traveller record is the same person as this account" |
| **Combining lists** | The app | "These two items are the same booking, show it once" |

Rules, in order:

1. The server has already checked that every item belongs to this customer (A4, A5). If an item carries a different customer ID, drop it and report an error.
2. Two items are the same booking if `id` matches.
3. If either `id` is missing, they are the same if the normalized `refNumber` matches.
4. If two items share a `refNumber` but have different `id` values, keep both and log it without personal data. Hiding a real booking is worse than showing two.
5. For duplicates, the one with the later `updatedAt` wins as a whole. If either has no `updatedAt`, the account copy wins.
6. Do not mix fields from two copies, with one exception: an empty field may be filled from the other copy. Never fill `price` or `status` this way, because an old value could mislead.
7. Never match on name, phone or passport number.

**Grouping (A6)**

| Group | Rule | Order |
|---|---|---|
| **New** | Return date is today or later. Uses departure date if there is no return date. Includes trips in progress and trips with no date yet | Soonest first, undated last |
| **Recent** | Return date has passed | Latest first |

The result must not depend on the order of the input, and merging the same data twice must change nothing.

## 8. Local data

| Data | Where | Cleared |
|---|---|---|
| Access and refresh tokens | `flutter_secure_storage` | On logout and failed refresh |
| Bookings | Memory only in v1 | On logout and app close |
| Enquiry being typed | Memory only | On successful send, discard, logout and app close |
| Sent enquiries, logged-in customers only: type, destination, date sent. No contact details | `flutter_secure_storage` | On logout |
| Settings such as theme | Not needed in v1 | |

There is no local database. See ADR-002.

**Caching rule.** In-memory or temporary disk cache only. v1 keeps bookings in memory, because a disk cache would leave personal travel data on the phone. Dio has no cache of its own, so a disk cache would also mean one more package. Server caches belong to the backend.

---

## 9. What the app expects from the API

The mock data is built on these expectations. They describe what the app needs. They do not describe how the real API behaves.

| ID | Expectation |
|---|---|
| **A1** | One API provides customer accounts and tells the app whether the email is verified |
| **A2** | Login returns a Bearer access token in JSON, plus a refresh token |
| **A3** | An unverified email returns 403 with a fixed code such as `EMAIL_NOT_VERIFIED`. 401 only means a bad or expired login |
| **A4** | The server works out the customer from the token, ignores any customer ID sent by the app, and returns 404 for someone else's booking |
| **A5** | `refNumber` lookup requires login and a second check. Linking happens on the server |
| **A6** | **New** means the trip has not finished yet. **Recent** means it has |
| **A7** | A missing price is `null` or absent, not `0`. Currency is sent with the price |
| **A8** | Customers can send enquiries from the app. Create, edit and discard apply before sending |
| **A9** | Enquiries work without login and reach the same team as the website's |

When one is settled, update this table and add an ADR if it changes the design. Who confirms each one, and what happens if it is wrong, is in the private notes.

---

## 10. API contract

The questions for the backend owner, their answers and the real endpoint names are in `private/BACKEND.md`. Live API work waits for those answers.

**Keeping addresses out of the source.** Base URLs and endpoint paths are read from build settings (`.env`, through `--dart-define-from-file`). The source code and `.env.example` hold placeholders only. This keeps them out of the public repository, but not out of the released app: anyone can extract build settings from an installed app, so the server must still protect every endpoint.

### Proposed response shape

Used by the mocks. This is our proposal, not a description of the real API. All values are fake.

```json
{
  "id": "000000000000000000000001",
  "refNumber": "TEST-0001",
  "status": "confirmed",
  "title": "10 Nights Umrah Package",
  "departureDate": "2027-02-10",
  "returnDate": "2027-02-20",
  "price": { "amount": "1250.00", "currency": "GBP" },
  "travellers": [{ "name": "Test Traveller", "passport": "*****0000" }],
  "updatedAt": "2027-01-05T09:30:00Z"
}
```

```json
{ "error": { "code": "EMAIL_NOT_VERIFIED", "message": "Please confirm your email." } }
```

---

## 11. Enquiry forms

These are the same enquiry forms customers know from the website. The exact request format is in `private/BACKEND.md`, and only the live repository uses it. Widgets, providers and mocks use the app's own names below.

### How sending works

```
App form ──> enquiry service (HTTPS) ──> the Travelshook team
```

The app never sends email itself. That would mean putting a mailbox password inside the app, where anyone could extract it.

### The forms

| Form | In the app |
|---|---|
| Umrah | v1 |
| Holiday | v1 |
| Flight | v1 |
| Top destination, "Book Your Journey" | v1.1, because it opens from a destination page |

### Umrah and holiday fields

Same fields in both forms, all required.

| App field | Umrah label | Holiday label | Rule |
|---|---|---|---|
| `fullName` | Full name | Full name | |
| `email` | Email address | Email address | Valid email |
| `phone` | Phone number | Phone number | |
| `location` | Your location | Your location | |
| `destination` | Ziyarat destination | Where to go? | |
| `tripDays` | Trip days | Trip days | 1 or more |
| `packageType` | Select package type | Select holiday category | From the list |
| `roomCount` | Total rooms | Total rooms | 1 or more, starts at 1 |
| `travellerCount` | Travellers | Travellers | 1 or more, starts at 1 |

**Umrah package types:** Economy, 3 Star, 4 Star, 5 Star, Ramadan, Shaban, Tailor Made.

**Holiday categories:** match the list shown on the website when the form is built.

### Flight fields

| App field | Label | Rule |
|---|---|---|
| `tripType` | Round trip, One way, Multi-city | One of the three |
| `origin`, `destination` | From, To | From the airport list. Not used for multi-city |
| `departDate` | Departure date | Required |
| `returnDate` | Return date | Round trip only. Required, and not before departure |
| `legs` | Flights | Multi-city only: 1 to 8, each with origin, destination and date |
| `adults`, `children` | Travellers | At least 1 adult, at most 9 in total. Children are under 18 |
| `cabin` | Cabin | Economy, Premium Economy, Business or First |
| `whatsApp` | WhatsApp | Required. It is the only contact detail this form collects |

The button says **Send flight enquiry**, not "Search flights", because no flights are shown.

### Responses

| Result | App shows |
|---|---|
| Accepted, and the reply says so clearly | Sent |
| 429 | "Please wait a minute, then try again." Details kept |
| Anything else, including a reply that cannot be read | Not sent. Details kept |

**The app checks every field before sending** and limits the length of each one. It does not rely on the server to catch mistakes.

### After sending

Everyone sees the "received" message. A logged-in customer also gets an **Enquiry submitted** card on the dashboard.

That card is saved on the phone only. It does not appear on another phone, disappears on logout, and does not change to "answered".
