# Hifaz Tracker — Copilot Instructions

These instructions are the permanent project guidance for Hifaz Tracker.
Follow them for all future project work.

## 1. Project Overview

Hifaz Tracker is a single-user, offline-first Quran memorization student
management application for a Hafiz-ul-Quran. It helps the Hafiz manage students,
record attendance, track monthly fee payment status, and review attendance
reports. Important application data remains on the device.

## 2. Technology Stack

- Flutter for the Android application and UI.
- Dart with sound null safety.
- SQLite for structured local persistent data.
- SharedPreferences for simple application preferences.
- Provider for state management unless an explicitly approved project decision
  establishes another approach.
- Flutter localization support for English and Urdu.

Add dependencies only when required by an approved implementation task. Do not
add these packages before the feature that needs them is being implemented.

## 3. Project Architecture

Use a clean, feature-based structure. Create feature directories as features
are implemented; the following is the target organization, not a requirement to
add placeholder screens or files during project initialization:

```text
lib/
  core/
    database/
    theme/
    constants/
    widgets/
    utils/
  features/
    onboarding/
    home/
    students/
    attendance/
    fees/
    reports/
    settings/
  main.dart
```

Responsibilities:

- `lib/`: Application source code.
- `lib/main.dart`: Application entry point and top-level app setup only.
- `lib/core/`: Cross-feature infrastructure and shared application concerns.
- `lib/core/database/`: SQLite setup, schema, migrations, and shared database
  access. Keep persistence code out of UI widgets.
- `lib/core/theme/`: Theme definitions and shared design tokens.
- `lib/core/constants/`: App-wide constants that are not better owned by a
  specific feature.
- `lib/core/widgets/`: Small, reusable presentation components shared across
  features.
- `lib/core/utils/`: Small, reusable utilities without UI or persistence
  responsibilities.
- `lib/features/`: Independent, user-facing application capabilities.
- `lib/features/onboarding/`: First-launch Hafiz profile setup.
- `lib/features/home/`: Home overview and navigation entry point.
- `lib/features/students/`: Student list and student create, edit, and delete
  flows.
- `lib/features/attendance/`: Attendance entry and individual attendance
  history.
- `lib/features/fees/`: Monthly fee payment-status tracking.
- `lib/features/reports/`: Attendance history and summaries.
- `lib/features/settings/`: Profile editing, language, theme, and preferences.

Within a feature, keep presentation, state management, and data access
separated. Use repositories to abstract persistence and services for reusable
operations where they are warranted. UI widgets must not contain database
queries or business rules. Avoid introducing extra layers without a concrete
need.

## 4. Application Requirements

### Onboarding

- On the first launch, ask for the Hafiz's name and save it locally.
- Display the saved name on the home screen.
- Allow the name to be changed in Settings.

### Students

- Add students using a name only.
- Display all students.
- Support editing and deleting students.

### Home

- Show the Hafiz's name.
- Provide Add Student functionality.
- Show basic student and attendance summaries.

### Attendance

- Support Present, Absent, and Leave statuses.
- Allow the user to select a date.
- Save attendance locally.
- Prevent duplicate attendance records for the same student and date.
- Provide an individual student's attendance history.

### Reports

- Show individual student attendance details.
- Display up to 12 months of available history.
- Summarize Present, Absent, and Leave by month.

### Fees

- Track monthly fee payment status only; do not track amounts or add
  complicated financial calculations.
- Show Paid in green with a tick and Unpaid in red.
- Allow switching between months.
- Preserve historical monthly payment records.

### Settings

- Allow selection of English or Urdu.
- Allow selection of Dark, Light, or System theme.
- Allow the Hafiz's name to be changed.
- Provide basic application preferences.

### Bottom navigation

The primary bottom navigation contains Home, Attendance, Fees, Reports, and
Settings.

## 5. Database Rules

- Use SQLite for structured application data and keep important data local.
- Do not use Firebase or cloud databases.
- Plan relationships for the Hafiz profile, students, attendance records, and
  monthly fee-status records. Attendance must be unique by student and date;
  monthly fee history must be retained for each student and month.
- Use schema migrations when the schema changes.
- Never delete user data during ordinary upgrades.
- Do not create database tables or persistence features until explicitly
  requested.

## 6. UI/UX Design Rules

- Use a premium dark navy background and emerald green primary accent.
- Build a clean, modern mobile interface with consistent spacing, typography,
  and reusable components.
- Use responsive layouts.
- Support Dark, Light, and System themes.
- Refer to user-provided screenshots when they are available.
- Avoid unnecessary animations and visual clutter.

## 7. Coding Rules

- Write clean, maintainable Dart code using null safety.
- Prefer small, reusable widgets and avoid unnecessarily large files.
- Keep business logic separate from presentation.
- Do not duplicate code or introduce unnecessary dependencies.
- Add concise code comments only when they clarify a non-obvious decision.
- Explain important architectural decisions in code when helpful.

## 8. What Not to Implement

Do not add:

- Firebase or authentication.
- Multi-user support.
- Cloud synchronization.
- Online payment gateways.
- Fee amount calculations.
- Unrequested Quran AI features.
- Live audio or video calling.
- Other unrequested advanced features.

## 9. Development Workflow

- Work in small, approved steps; do not implement the whole application at
  once.
- Before starting a task, inspect the existing code.
- Modify only files relevant to the current task.
- Run `flutter analyze` after implementation and run relevant tests.
- Fix errors introduced by the changes.
- Do not declare success without verification; report modified files and test
  results.
- Ask for approval before moving to the next major step.

## 10. Git Rules

- Make a meaningful Git commit after every successfully completed step.
- Use descriptive commit messages.
- Never commit broken or untested work.
- Never push to GitHub without explicit user approval.
- Do not create or publish a GitHub repository automatically.

## 11. Current Development Status

Only project initialization and these master instructions are being completed
currently. No application screens, database tables, or business features are
implemented. Future features must be implemented only when explicitly
requested.
