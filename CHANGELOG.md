# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [4b08773] - 2026-12-26 12:35:20 IST

- **Progression**: `2ddfe14` --> `f86d82f` --> `4b08773`
- **Old Commit Hash**: `2ddfe14`
- **New Commit Hash**: `4b08773`
- **Timestamp (IST)**: `2026-12-26 12:35:20 IST`
- **Commit Message**: `chore(pages): configure base href for test-01 GitHub Pages`

### Progression Summary
Updated root index.html base href from /APP/ to /test-01/ so the published ExamCalm Flutter web app loads cleanly at https://srideetsana22k24-afk.github.io/test-01/.
Updated the live demo link in README.md and pointed origin to https://github.com/srideetsana22k24-afk/test-01.git.

### Keylogger Report
No new keylogger log was recorded for this session (the newest local log remains 2026-12-25__23-18-52.log, unrelated to coding).
This configuration change was created cleanly in the Antigravity workspace for pushing to test-01.

---

## [2ddfe14] - 2026-12-26 12:07:30 IST

- **Progression**: `ced20a7` --> `2b6f081` --> `2ddfe14`
- **Old Commit Hash**: `ced20a7`
- **New Commit Hash**: `2ddfe14`
- **Timestamp (IST)**: `2026-12-26 12:07:30 IST`
- **Commit Message**: `feat(pages): publish ExamCalm web build for GitHub Pages`

### Progression Summary
Rebuilt the ExamCalm Flutter web app with --base-href=/APP/ so it renders properly at https://srideetsana22k24-afk.github.io/APP/.
Published the compiled Flutter web bundle (index.html, main.dart.js, flutter_bootstrap.js, canvaskit/, assets/, icons/) to the repository root with .nojekyll so GitHub Pages serves the live app instead of Jekyll's README page.
Updated Source-Code/web/index.html title/metadata to ExamCalm and replaced the root README.md placeholder with ExamCalm documentation and the live demo link.
Preserved Source-Code/, apk/, setup/, and assets/README.md intact with zero collisions.

### Keylogger Report
No new keylogger log was generated for this session (the newest local log remains 2026-12-25__23-18-52.log, unrelated to coding).
This GitHub Pages build and commit were created cleanly inside the Antigravity workspace and pushed directly to origin main.

---

## [ced20a7] - 2026-12-26 11:05:10 IST

- **Progression**: `0bc95d4` --> `ced20a7`
- **Old Commit Hash**: `0bc95d4`
- **New Commit Hash**: `ced20a7`
- **Timestamp (IST)**: `2026-12-26 11:05:10 IST`
- **Commit Message**: `feat: build complete ExamCalm Flutter student wellness app`

### Progression Summary
Scaffolded and completed the ExamCalm Flutter student wellness app (Android + Web) inside Source-Code/ with Cream Light and Soft Evening Material 3 themes.
Implemented onboarding, adaptive Home dashboard, exam & topic CRUD, countdown revision planner with day/week views and tight-schedule adjustment, and offline shared_preferences persistence.
Added guided Breathing and 5-4-3-2-1 Grounding flows, persistent task-linked Study & Break Timer, Positive Self-Talk, Worry-to-Plan Converter, Progress summaries, and full Settings controls.
Verified with flutter analyze (0 errors, 0 warnings), 16 passing unit/widget/persistence tests, and a successful flutter build web --release bundle.

### Keylogger Report
The newest local log file in setup/keylogger/Windows/logs/ is 2026-12-25__23-18-52.log (1,944 bytes).
It does not capture editor or terminal coding activity for this ExamCalm Flutter implementation (the session records unrelated browser activity).
All app changes in this commit were authored and verified inside the Antigravity workspace and committed cleanly from Source-Code/.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
