# Travelshook App — CLAUDE.md

## Stack & Architecture
- Flutter (Dart) + Riverpod (`flutter_riverpod`) + `Dio` + `flutter_secure_storage` + `shadcn_ui` + `lucide_icons_flutter`.
- Consumes an external CRM API over HTTPS only.
- **No app-side database:** use in-memory/temp-disk caching (`Dio` memory/temp cache) and secure token storage only.
- **Strict repo boundary:** do not reference, assume access to, or modify the company's website/admin repo.
## Source of Truth (Read Before Coding)
- Check `docs/PRD.md`, `docs/ARCHITECTURE.md`, `docs/DESIGN.md`, `docs/SECURITY.md`, `docs/TEST_PLAN.md`, and `rules/TASKS.md` before implementing a task.
- Keep `docs/DECISIONS.md` and `docs/MEMORY.md` aligned when architecture choices change.

## Domain Rules
- Enforce the email-verification gate and token/cookie auth handling through the API/repository layer.
- Support `refNumber` lookup and merge into **Recent** and **New** booking buckets.
- Keep mock-first development working via Riverpod repository overrides.

## Anti-AI-Slop & UI Rules
- Follow `docs/DESIGN.md` tokens (`ShadThemeData`, spacing, typography) and `LucideIcons`; avoid ad-hoc inline hex colors, raw clutter, or unrequested redesigns.
- Implement all states on screens: loading, unverified email, empty/no-match `refNumber`, merged history, error, and 401/auth expiry.
- Run Unbland audits (`Unbland main`) and screenshot reviews against Mobbin/emulator captures before calling UI done.

## Branch & Workflow Discipline
- One branch = one vertical slice (e.g., `feat/auth-login-signup`, `feat/bookings-ref-merge`, `feat/dashboard-ledger`).
- Stay scoped to the current branch's feature; do not edit unrelated modules unless required by a shared contract.
- Never commit `.env` or secrets (`.env.example` only).
- This repo is public: never commit API keys, tokens, signing keystores, or internal company credentials/URLs.

## Quality Gate & Response Style
- Before finishing code changes, verify with `dart format .`, `flutter analyze`, and `flutter test`.
- For code snippets, include a brief walkthrough: **what it does**, **how it works**, and **gotchas**.
- When debugging an error, diagnose root cause, file, smallest fix, and test first before rewriting code.