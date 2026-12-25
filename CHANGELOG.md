# Changelog

## [2.6.0] - 2026-12-25

### Features

- split library into bodyweight and gym categories with raster icons
## [2.5.0] - 2026-12-21

### Features

- enable editing workouts from cards and detail screen
## [2.4.0] - 2026-12-21

### Features

- first-time feature tour, per-set tracking & default SFX off
## [2.3.0] - 2026-12-20

### Features

- replace onboarding dumbbell icon with Saitama logo
## [2.2.0] - 2026-12-20

### Features

- add animated loading screen and refactor codebase into components
## [2.2.0] - 2026-12-20

### Features
- Add an animated Saitama loading screen (sprite sheet) shown while the app initializes
- Replace the native splash-screen icon with a plain background so the loading screen takes over seamlessly

### Code Improvements
- Refactor screens and services into smaller, reusable components (validation, workout statistics, reminder scheduler, backup export, notifications, dialogs, and per-screen widgets)
- Remove unused image assets (legacy app icons and native splash images)

## [2.1.0] - 2026-12-20

### Features
- Add workout sharing and green card UI

## [2.0.0] - 2026-12-20

### Breaking Changes
- Major redesign — modern color palette and workout reminders

### Features
- Redesign color palette to a modern fitness identity (emerald, navy, orange) through centralized ThemeData & ColorScheme
- Add workout reminder/alarm on today's workouts with future-time validation (rejects past times)

### Bug Fixes
- Fix workout detail percentage to count repetitions instead of the total across all sets
- Disable the "Tandai selesai" button and the + stepper until the target is reached
- Replace font glyphs (✓, 🎉) with Material icons

### Code Improvements
- Extract the shared reminder flow into a single reusable widget/helper
- Add semantic status colors (success, warning, error, info) to the palette

## [1.2.1] - 2026-12-19

### Bug Fixes

- show dynamic app version instead of hardcoded value
## [1.2.0] - 2026-12-19

### Features
- Add data backup and restore with zip compression

## [1.1.0] - 2026-12-19

### Features
- Add background music and sound effects
- Improve workout deletion with swipe and confirmation

### Code Improvements
- Rebrand app to MyWorkout

## [1.0.0] - 2026-12-19

### Features
- Aplikasi pelacak latihan MyWorkout (Bahasa Indonesia)
