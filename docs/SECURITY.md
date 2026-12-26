# Security

## 1. What we protect

| Data | Why it matters |
|---|---|
| Login tokens | Whoever holds one can act as the customer |
| Bookings and travel dates | Show when someone is away from home |
| Passport details | Identity fraud |
| Names, contact details, invoices, enquiry messages | Personal data |

An Umrah booking can also hint at someone's religion. The app does not label, group or target customers on that basis.

## 2. The rule behind everything else

**The app is not a security boundary.** Anyone can read what is inside it, change it, or call the API without it. Ownership checks, masking and attempt limits must be on the server. Checks in the app are only for convenience.

## 3. Tokens

| Rule | Detail |
|---|---|
| Storage | `flutter_secure_storage` only. Never `shared_preferences`, files or logs |
| Transport | `Authorization` header only. Never in a URL |
| Destination | Only the CRM API host. The enquiry service, image hosts and any other host never receive it |
| Lifetime | Short access token, with a refresh token that is replaced on use |
| Logout | Ask the server to cancel the token, then clear local data **even if that call fails** |
| Unreadable storage | If stored tokens cannot be decrypted, clear them and show login. Do not crash |
| Passwords | Sent once at login. Never stored |

**If the API only supports cookies,** treat the cookie exactly like a token: secure storage, our host only, cleared on logout.

## 4. Android settings

Checked in a new Flutter project. Both need changing in TASK-002.

| Setting | Why |
|---|---|
| Set `android:allowBackup="false"` in the main `AndroidManifest.xml` | Not set by default. The [storage plugin's documentation](https://pub.dev/documentation/flutter_secure_storage/latest/) asks for it, because restored backups can make stored tokens unreadable |
| Add the `INTERNET` permission to the **main** manifest | Flutter only adds it for debug and profile. Without it, the app works on the emulator and fails in release |

## 5. Transport

- HTTPS only, for staging as well as production.
- Never switch off certificate checks to "make it work". Ask for the certificate to be fixed.
- Plain HTTP is allowed only for a mock server on your own laptop, in debug builds.
- Certificate pinning is not in v1. If the server's certificate changes, pinning can lock everyone out until they update.

## 6. Least privilege

- The app uses only the customer's own token. It never holds an admin, staff or database credential.
- It asks the CRM only for fields it shows. If the API sends more, ask for less. Do not just hide it.
- Android permissions in v1: `INTERNET` only.
- Staging and production use separate accounts and data.
- The app sends enquiries through the enquiry service and never by email directly. It holds no mailbox address or password.
- The enquiry form asks only for what the website's form asks. It must not ask for passport details.

## 7. Secrets and configuration

`--dart-define-from-file=.env` is for **settings, not secrets**. The values are [compiled into the app](https://www.codewithandrea.com/articles/flutter-api-keys-dart-define-env-files/) and can be extracted from it. A secret belongs on the server.

| Never commit | If it happens |
|---|---|
| `.env`, signing keys, `key.properties`, real customer data | Treat it as leaked. Change the key or password first, then remove the file. Deleting it in a new commit does not remove it from Git history |

## 8. Public repository

Anyone can read this repository, including every old commit. Deleting a file later does not remove it from history or from other people's copies.

| Goes in the repository | Goes in `private/` or `.env` |
|---|---|
| App code, tests, fake data | Real addresses and endpoint names |
| Design, decisions and tasks | Questions and answers about the backend |
| `.env.example` with placeholders | Anything about people, suppliers, costs or complaints |

`private/` ignores itself through its own `.gitignore`. Passwords and signing keys do not belong there either. Use a password manager.

**Before every push,** run these two commands. Both should print nothing.

```
git ls-files -ci --exclude-standard
git grep --cached -n -I -i -E -f private/check-terms.txt
```

The first lists committed files that should be ignored. The second searches committed text for internal terms and common key formats. It only finds what is on its list, so still read your diff.

## 9. Errors and logs

- Customers see plain wording from [DESIGN.md](DESIGN.md#8-wording). Never a stack trace, URL, status code or server message.
- Logs may hold: the endpoint path without IDs, status code, failure type, and the server's request ID.
- Logs must not hold: tokens, passwords, emails, names, references, passport numbers, or request and response bodies.
- **Dio's `LogInterceptor` prints request headers by default, including the token.** If it is used at all, use it only in debug with `requestHeader: false`.
- Remove personal data before pasting an error into a bug report, a chat or an AI tool.

## 10. Release checklist

- [ ] Ownership tests OWN-01 to OWN-05 pass on staging
- [ ] No token or personal data in the logs of a release build
- [ ] `allowBackup` is off and only the `INTERNET` permission is requested
- [ ] Mocks are off and the base URL is the production HTTPS address
- [ ] Git history searched for secrets
- [ ] Signing key is backed up in a second safe place
- [ ] Privacy policy and Play data safety form match what the app does
- [ ] Store rules on account deletion checked
