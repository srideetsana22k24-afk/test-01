# ExamCalm

A calm, reassuring student wellness & revision routine app built with **Flutter (Material 3)**.

**Live App (GitHub Pages):** https://srideetsana22k24-afk.github.io/test-01/

## Key Features

- **Welcoming Onboarding** — Set up your name, first exam, topics, daily study comfort limit, preferred session/break lengths, and an optional mood check-in.
- **Adaptive Home Dashboard** — Next exam spotlight, days remaining, topic completion, today’s next task, next suggested break, reassuring daily note, and empty-exam state.
- **Exam & Topic Management** — Add, edit, and delete exams and topics with effort estimates, notes, confirmation dialogs, and live sync across the app.
- **Countdown Revision Planner** — Turns exam topics into a balanced day-by-day plan within your daily limit, builds in review time, offers kind adjusted plans when time is tight, supports **Day | Week** views, moving tasks, and stale-plan regeneration.
- **Calm Tools & Persistent Study Timer** — Guided **Breathing** and **5–4–3–2–1 Sensory Grounding** (reduced-motion aware, post-exercise check-in), task-linked **Study & Break Timer** with visible break reminders and refresh persistence, **Positive Self-Talk** scripts & favorites, **Worry-to-Plan Converter**, and **Thought Reframer**.
- **Progress & Settings** — Positive weekly rhythm chart with accessible text summary, upcoming exams, check-in/session logs, editable study/break preferences, Cream Light / Soft Evening themes, and confirmation-gated data reset/clear.

## Project Structure

- `Source-Code/` — Flutter application source code, tests (`flutter test`), and web/Android configuration.
- `apk/` — Generated Android release packages (when built with Android SDK).
- `assets/` — Project screenshots and bundled web assets.
- `setup/` — Template agent and changelog progression workflow.

## Run Locally

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080
flutter test
```
