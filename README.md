# hifaz_tracker

Hifaz Tracker is an offline-first student management app for a Hafiz-ul-Quran.

The project is currently initialized as an Android Flutter application. See
[.github/copilot-instructions.md](.github/copilot-instructions.md) for the
project architecture, requirements, and development workflow.

Reports include individual and class attendance summaries, monthly fee
comparisons, responsive charts, and offline PDF export. Report values are
calculated from the existing local SQLite records and are not stored separately.

Settings supports English and Urdu (including right-to-left layout), Light,
Dark, and System appearance, and local editing of the Hafiz profile. Language
and appearance preferences are stored on-device. UI translations are maintained
in `lib/l10n/*.arb` and generated with `flutter gen-l10n`. Urdu PDF reports use
the bundled Noto Naskh Arabic font under the SIL Open Font License; see
`assets/fonts/OFL.txt`.
