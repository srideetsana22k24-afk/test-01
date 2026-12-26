# ExamCalm (`Source-Code/`)

A warm, reassuring student wellness mobile & web app built with **Flutter (Material 3)**.

## Running locally

```powershell
cd Source-Code
C:\flutter\bin\flutter.bat pub get
C:\flutter\bin\flutter.bat run -d chrome --web-port=8080
C:\flutter\bin\flutter.bat run            # Android device / emulator
```

## Verify & build

```powershell
C:\flutter\bin\flutter.bat analyze
C:\flutter\bin\flutter.bat test
C:\flutter\bin\flutter.bat build web --release
C:\flutter\bin\flutter.bat build apk --release   # requires Android SDK
```

## Main sections

- **Home** — Calm welcome overview, mood check-in, today's soft revision flow, upcoming exam horizon, and daily reminders.
- **Planner** — Flexible revision routine with day/subject filters, energy tags, add-block sheet, complete/reschedule/remove actions.
- **Calm Tools** — Interactive guided breathing studio (Box, 4–7–8, Gentle 4–6 Sigh), 5–4–3–2–1 grounding checklist, soft focus timer, and thought reframer.
- **Progress** — Encouraging weekly study & calm rhythm bar chart, subject comfort bars, mood check-in history, and calm reset logs.
- **Settings** — Personal greeting, study pace, Cream Light / Soft Evening / Match Device theme, low-pressure & reduced-motion switches, and sample data restore.

## Visual System

- Material 3 palette defined in `lib/theme/exam_calm_theme.dart` (warm cream canvas, soft lavender, muted blue, gentle sage green, warm sand accents — Cream Light & Soft Evening themes).
- Responsive app shell in `lib/widgets/app_shell.dart`: top bar + bottom `NavigationBar` + slide-in `Drawer` on mobile, `NavigationRail` on tablet, inline pill navigation on desktop.
- Offline-first local persistence via `shared_preferences`.
