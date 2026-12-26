# Test plan

## 1. Approach

| Level | Covers | Tool | When |
|---|---|---|---|
| Unit | Normalizers, merge, error mapping, auth interceptor | `flutter_test`, `mocktail` | Every task that touches them |
| Widget | Every screen in every state | `flutter_test` with provider overrides | Every screen task |
| Manual on emulator | Real flow, back button, large text, aeroplane mode | Android Emulator | Before each merge that changes a screen |
| Staging check | Real API with a test account and fake data | Emulator plus staging | After the contract is confirmed |

**Rules**

- Test data is always fake. No real names, references or passport numbers, including in screenshots.
- Tests never call the real API.
- A bug fix starts with a test that fails because of the bug.
- After a failure, re-run only the failing tests while fixing. Run everything once before merging.

**Where a check counts.** Tests marked **Server** can only be proved against staging. A passing mock test shows the app reacts correctly, not that the server is secure.

## 2. Login and unverified email

| ID | Test | Expected | Level |
|---|---|---|---|
| AUTH-01 | Verified customer, correct password | Dashboard opens, token stored | Widget, Staging |
| AUTH-02 | Wrong password | One message that does not reveal whether the email exists. Email stays filled in | Widget, Staging |
| AUTH-03 | Empty or badly formed email | Error beside the field, no request sent | Widget |
| AUTH-04 | Unverified email | Confirm-your-email screen, no booking request sent | Widget, Staging |
| AUTH-05 | Send the email again | Success message, then a wait before it can be used again | Widget, Staging |
| AUTH-06 | Confirm email, then log in again | Dashboard opens | Staging |
| AUTH-07 | Tap Login twice quickly | One request | Widget |
| AUTH-08 | Restart the app while logged in | Dashboard, without the login screen flashing first | Manual |
| AUTH-09 | Logout, then press Back | Login screen stays, no bookings visible | Widget, Manual |
| AUTH-10 | Customer A logs out, customer B logs in | None of A's data appears, even briefly | Unit, Manual |
| AUTH-11 | Use the old token after logout | 401 | **Server** |

## 3. 401 and access control

| ID | Test | Expected | Level |
|---|---|---|---|
| ACC-01 | Access token expired, refresh works | Request repeated once, customer notices nothing | Unit, Staging |
| ACC-02 | Refresh rejected | Tokens cleared, login screen with explanation | Unit, Widget |
| ACC-03 | Five requests get a 401 together | One refresh call | Unit |
| ACC-04 | Repeated request also gets a 401 | No loop, login screen | Unit |
| ACC-05 | No signal during refresh | Still logged in, offline message | Unit |
| ACC-06 | 403 or 404 from any endpoint | No refresh, no automatic retry | Unit |
| ACC-07 | Request without a token, or with an altered one | 401 | **Server** |

## 4. Ownership

| ID | Test | Expected | Level |
|---|---|---|---|
| OWN-01 | Customer A requests B's booking by ID | 404 and none of B's data | **Server** |
| OWN-02 | A requests B's invoice, if invoices exist | 404 | **Server** |
| OWN-03 | A adds B's customer ID or email to a request | Ignored. Only A's data returned | **Server** |
| OWN-04 | A looks up B's `refNumber` | Same response as a reference that does not exist | **Server** |
| OWN-05 | Many wrong lookups in a row | 429 | **Server** |
| OWN-06 | A response contains a full passport number | Not shown, stored or logged. Reported to the backend owner | Unit, Staging |

OWN-01 to OWN-05 must pass on staging before any real customer uses the app.

## 5. `refNumber` lookup and merge

| ID | Test | Expected | Level |
|---|---|---|---|
| MRG-01 | Lookup finds an older booking | Appears once, in the right group | Widget |
| MRG-02 | Lookup finds a booking already listed | Still appears once | Unit |
| MRG-03 | `" abc-123 "` and `ABC-123`, one of them with no `id` | Treated as the same booking | Unit |
| MRG-04 | Same `refNumber`, different `id` | Both kept, problem logged | Unit |
| MRG-05 | Two copies, one updated later | Later copy wins | Unit |
| MRG-06 | Two copies, one with no `updatedAt` | Account copy wins | Unit |
| MRG-07 | Winner has no price, other copy has one | Price stays "to be confirmed" | Unit |
| MRG-08 | Same data merged twice, or in another order | Identical result | Unit |
| MRG-09 | Item with a different customer ID | Dropped and reported | Unit |
| MRG-10 | Same traveller name, different booking | Not merged | Unit |
| MRG-11 | Trip ends today | In **New** | Unit |
| MRG-12 | Trip ended yesterday | In **Recent** | Unit |
| MRG-13 | Trip has no dates | At the end of **New**, "Dates to be confirmed" | Unit, Widget |
| MRG-14 | Reference not found | The standard message from DESIGN section 8 | Widget |

## 6. Messy CRM data

| ID | Test | Expected | Level |
|---|---|---|---|
| NRM-01 | `_id` as a string and as `{"$oid"}` | Same clean `id` | Unit |
| NRM-02 | Price missing, `null`, `""` or `"abc"` | `null`, shown as "Price to be confirmed" | Unit, Widget |
| NRM-03 | Price `1250`, `"1250"` and `"1,250.00"` | All read as 1250.00 | Unit |
| NRM-04 | Price is exactly `0` | "Price to be confirmed", until the API contract says otherwise | Unit |
| NRM-05 | Status the app does not know | "Status unavailable", no crash | Unit, Widget |
| NRM-06 | One broken item among five | Four shown, plus a notice | Unit, Widget |
| NRM-07 | Date-only value, with the phone set to different time zones | Same calendar day | Unit |
| NRM-08 | HTML error page instead of JSON | "Something went wrong", no crash | Unit |

## 7. Enquiry form (create, edit, discard, send)

| ID | Test | Expected | Level |
|---|---|---|---|
| ENQ-01 | Fill in valid details and send | Sent once, "received" message shown, form cleared | Widget, Staging |
| ENQ-02 | Send with a required field empty or a bad email | Error beside the field, nothing sent | Widget |
| ENQ-03 | Change details before sending | The latest values are sent | Widget |
| ENQ-04 | Tap Send twice quickly | One request | Widget |
| ENQ-05 | Offline or server error | Typed details kept, "couldn't send" message | Widget |
| ENQ-06 | Timeout | "Not sure" message, no automatic resend | Unit, Widget |
| ENQ-07 | Discard after typing something | Asks first. Confirm clears it, Cancel keeps it | Widget |
| ENQ-08 | Discard an untouched form | Closes without asking | Widget |
| ENQ-09 | Press Back while typing | Same confirmation as Discard | Widget, Manual |
| ENQ-10 | Send without being logged in | Works. No login token is attached | Unit, Staging |
| ENQ-11 | Customer A types, logs out, customer B opens the form | None of A's details appear | Unit |
| ENQ-12 | Send a test enquiry on staging | Staff can see it, with every field correct | **Server** |
| ENQ-13 | Send enquiries too quickly | 429, "wait a minute" message, details kept | Widget, **Server** |
| ENQ-14 | Umrah, holiday, round trip, one way and multi-city | Every field in ARCHITECTURE section 11 is sent, with the right value | Unit |
| ENQ-15 | Round trip with no return date, or a return before departure | Error beside the field, nothing sent | Widget |
| ENQ-16 | 0 adults, or more than 9 travellers | Cannot be selected | Widget |
| ENQ-17 | 200 with `"success": false`, or a reply that is not JSON | Treated as not sent | Unit |
| ENQ-18 | Send while logged in | "Enquiry submitted" card appears, still there after a restart, gone after logout | Widget, Manual |

**Do not test against the live website.** Every send reaches the real team. Use mocks, then an agreed test route. For ENQ-13, never use the live site.

## 8. Screen states

For each data screen, one widget test per state in [DESIGN.md section 7](DESIGN.md#7-screen-states). By hand, also check text size at 200%, a small screen, dark mode, and TalkBack reading each card sensibly.

## 9. Before release

- [ ] All automated tests pass
- [ ] OWN-01 to OWN-05, ACC-07 and AUTH-11 pass on staging
- [ ] ENQ-12 and ENQ-13 pass on staging
- [ ] A **release** build has been installed and tested, not only debug
- [ ] The release build refuses to start with mocks switched on
- [ ] Bookings match the CRM on the agreed test set
- [ ] The [SECURITY.md](SECURITY.md) checklist is complete
