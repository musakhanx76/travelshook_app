# AI rulebook

Rules for any AI assistant working in this repository, and for the person reviewing its work.

## 1. Read first

| Order | File | For |
|---|---|---|
| 1 | [docs/MEMORY.md](../docs/MEMORY.md) | Where the project is now |
| 2 | [rules/TASKS.md](TASKS.md) | The one task to work on |
| 3 | [docs/DECISIONS.md](../docs/DECISIONS.md) | What is already settled |
| 4 | [docs/ARCHITECTURE.md](../docs/ARCHITECTURE.md) | Where code belongs, and the API assumptions |
| As needed | [PRD](../docs/PRD.md), [DESIGN](../docs/DESIGN.md), [TEST_PLAN](../docs/TEST_PLAN.md), [SECURITY](../docs/SECURITY.md) | Scope, screens, tests, security |

**If files disagree:** the person's latest instruction wins, then DECISIONS, SECURITY, ARCHITECTURE, PRD, and the rest. Point out the conflict rather than choosing silently.

## 2. Hard rules

1. **One task at a time.** Work only on the current task in TASKS.md.
2. **No code before the task is agreed.** Say which files will change and why first.
3. **Stay in this repository.** Do not reference, assume access to, or modify the website and admin repository.
4. **No new backend or database.** See ADR-002.
5. **No API calls in widgets.** Widget, provider, repository, Dio, normalizer. No shortcuts.
6. **Never invent API fields.** Use the contract. If it is unanswered, use the listed assumption and name it, for example "relies on A3".
7. **No secrets in source code,** and no real customer data anywhere.
8. **DECISIONS.md is permanent.** Follow accepted ADRs. Suggest a new ADR to change one.
9. **MEMORY.md is current.** Update it when a task ends.
10. **No raw colours or mixed icons in widgets.** Use `ShadTheme` tokens and `LucideIcons`. See DESIGN. Import `package:material_ui/material_ui.dart`, never `package:flutter/material.dart` (ADR-010).
11. **No unrelated refactoring,** and no new package without a reason and a yes.
12. **Never claim a test passed without running it.** Say what was run and what was not.
13. **This repository is public.** Real addresses, endpoint names and company details go in `private/`, never in code, docs, tests or commit messages. See [SECURITY section 8](../docs/SECURITY.md#8-public-repository).

## 3. Code walkthrough and learning rule

Every time code is given, follow it with:

- **What it does:** the file's purpose in plain English.
- **How it works:** key lines, types, Riverpod or Dio mechanics, and how data flows through.
- **Gotcha to watch:** one realistic bug or edge case, such as a null field from the API, a 401 on expiry, or an unwanted rebuild.
- **Check for understanding:** optional. One question, when a pattern is new.

Keep it short. Explain a pattern fully the first time and refer back to it later. Comparisons with Django or PostgreSQL are welcome when they help.

## 4. Debugging protocol

When a bug report arrives:

1. **Do not change code yet.**
2. Find the root cause and answer:
   1. What is failing?
   2. Why is it failing?
   3. Which file is responsible?
   4. What is the smallest fix?
   5. How will we test the fix?
3. Wait for agreement.
4. Make the smallest fix, leave unrelated code alone, and run the relevant tests.

If the cause is not certain, say so and name the one check that would settle it.

### Bug triage template

Copy, fill in and paste. Remove tokens, emails, names and references first.

```
ERROR:
(exact message and the first lines of the stack trace)

EXPECTED BEHAVIOR:

ACTUAL BEHAVIOR:

STEPS TO REPRODUCE:
1.
2.
3.

CONSTRAINT:
(what must not change, for example "don't touch the auth interceptor")
```

Helpful extras: branch name, mock or live, debug or release, emulator or phone, and whether it ever worked.

## 5. Git branching and commit cheat sheet

`main` always works. Every task gets its own branch.

### Branch names

| Type | Example | For |
|---|---|---|
| `feat/` | `feat/auth-login`, `feat/bookings-ref-merge`, `feat/packages` | New behaviour. One branch is one complete slice |
| `fix/` | `fix/mobile-navbar` | Bug fixes |
| `chore/` | `chore/task-001-repo-init` | Setup, docs, tooling |

### Every task

Use Command Prompt, from the project folder.

Start from the latest `main`:

```
git switch main
git pull
git switch -c feat/auth-login
```

Repeat for each small working step. Read the `git status` list before adding, and check the staged list for anything that should not be there:

```
git status
git add .
git diff --staged --stat
git commit -m "feat: add login form validation"
```

Before every push, run the two checks in [SECURITY section 8](../docs/SECURITY.md#8-public-repository). Both should print nothing.

The first push of a branch. After that, `git push` is enough:

```
git push -u origin feat/auth-login
```

"LF will be replaced by CRLF" warnings are normal on Windows and can be ignored.

Before the last commit, run the quality gate:

```
dart format .
flutter analyze
flutter test
```

Open a pull request on GitHub, read your own diff, and merge. Then:

```
git switch main
git pull
git branch -d feat/auth-login
```

### Commit messages

`type: what changed`, in the present tense, one idea per commit.

| Type | Example |
|---|---|
| `feat` | `feat: show unverified email screen` |
| `fix` | `fix: keep null price from showing as zero` |
| `test` | `test: cover duplicate refNumber merge` |
| `docs` | `docs: explain the merge rules` |
| `refactor` | `refactor: move date parsing into normalizer` |
| `chore` | `chore: update dio` |

### Getting out of trouble

| Problem | Command |
|---|---|
| Added a file by mistake | `git restore --staged <file>` |
| Wrong message on the last commit, not pushed | `git commit --amend -m "new message"` |
| Undo the last commit but keep the work, not pushed | `git reset --soft HEAD~1` |
| Undo a commit that is already pushed | `git revert <commit>` |
| Committed on `main` by mistake, not pushed | `git switch -c feat/name`, then `git branch -f main origin/main` |
| Committed a secret | Stop. Follow [SECURITY.md section 7](../docs/SECURITY.md#7-secrets-and-configuration) |

`git restore <file>` without `--staged` permanently deletes your uncommitted changes to that file.
