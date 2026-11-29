# QuranClass Pro

<p align="center">
  <img src="./assets/images/app_icon.png" width="160" alt="QuranClass Pro app icon">
</p>

**QuranClass Pro** is an offline-first Android app for managing a Quran class. Keep student details, daily attendance, monthly fee status, and class reports together on your device.

## Features

- Add, edit, and remove students, and see an at-a-glance class and attendance summary on the home screen.
- Record Present, Absent, or Leave for a selected date, and review each student's attendance history.
- Track each student's Paid or Unpaid status by month, switch months, and review fee history.
- Explore individual attendance, class attendance, and monthly fee reports with charts and up to 12 months of comparisons.
- Save or share attendance and fee reports as PDF files.
- Use the app in English or Urdu, including right-to-left Urdu layouts, and choose Light, Dark, or System appearance.
- Keep app records and preferences on-device for offline use.

## Screenshots

<p align="center">
  <strong>Home</strong><br>
  Class overview, today's attendance summary, and student list.<br>
  <img src="./screenshots/home.png" width="300" alt="QuranClass Pro home screen">
</p>

<p align="center">
  <strong>Attendance</strong><br>
  Record daily attendance and open a student's attendance history.<br>
  <img src="./screenshots/attendance.png" width="300" alt="QuranClass Pro attendance screen">
</p>

<p align="center">
  <strong>Fees</strong><br>
  Update monthly Paid or Unpaid status and review previous months.<br>
  <img src="./screenshots/fees.png" width="300" alt="QuranClass Pro fees screen">
</p>

<p align="center">
  <strong>Reports</strong><br>
  Review student attendance details, class summaries, and fee comparisons.<br>
  <img src="./screenshots/reports.png" width="300" alt="QuranClass Pro reports screen">
</p>

<p align="center">
  <strong>Settings</strong><br>
  Edit the Hafiz profile and choose language and appearance preferences.<br>
  <img src="./screenshots/settings.png" width="300" alt="QuranClass Pro settings screen">
</p>

## Technology

- **Flutter** and **Dart** (the project SDK constraint is Dart `^3.13.7`)
- **SQLite** using `sqflite` and `path` for local student, attendance, and fee records
- **Provider** for app state management
- **SharedPreferences** for local profile, language, and appearance preferences
- **Flutter localization** with English and Urdu translations
- **fl_chart** for report charts
- **pdf**, **file_picker**, and **share_plus** for creating, saving, and sharing PDF reports

## Install on Android

Download and install the released APK:

**[Download QuranClass Pro v1.0.0 (APK)](https://github.com/awaisAliShah99/QuranClass-Pro/releases/download/v1.0.0/app-release.apk)** · [View release notes](https://github.com/awaisAliShah99/QuranClass-Pro/releases/tag/v1.0.0)

After downloading, open the APK on your Android device and follow the installation prompts. Android may ask you to allow installation from the app used to download or open the file.

## Run from source

1. Install the Flutter SDK with a Dart version satisfying the constraint in `pubspec.yaml` (`^3.13.7`), and set up an Android device or emulator.
2. Clone this repository, then open a terminal in the project directory:

   ```sh
   git clone https://github.com/awaisAliShah99/QuranClass-Pro.git
   cd QuranClass-Pro
   ```

3. Fetch dependencies and run the app:

   ```sh
   flutter pub get
   flutter run
   ```
