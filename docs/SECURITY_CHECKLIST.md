# Security checklist

| Item | Status |
|---|---|
| No secrets, keys or tokens in the project (text scan of all files) | Verified (static scan) |
| Private files ignored by Git (SETUP.md, keystores, env files, Firebase configs) | Verified (read .gitignore) |
| No backend, no network calls, no analytics, no ads | Verified (code review; app has no internet permission once generated) |
| Data stays on device; export and delete-all provided | Implemented, not run |
| Input validation (amount ranges, name length) | Implemented, unit-tested logic, not run |
| Corrupt local data does not crash the app | Implemented, not run |
| Sensitive tokens in secure storage | Not applicable (no tokens) |
| Permission rules tests (user A vs user B) | Not applicable (single local user) |
| Release shrinking/obfuscation | Prepared in SETUP.md build command, not run |
| Dependency audit (one runtime package, pinned versions) | Not verified (versions not checked against pub.dev here) |
| Android backup of app data | Not verified (default Android backup stays on; see SETUP.md) |
| Device-level protection (screen lock) | Out of scope |
