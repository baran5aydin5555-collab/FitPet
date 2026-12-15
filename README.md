# FitPet 🐾

A mobile-first fitness companion app built with Flutter. Your training progress helps your animal companion grow alongside you.

## Current foundation

- Flutter app shell with a premium dark-purple visual direction and light/dark theme switching.
- Home dashboard with Companion card, weekly activity preview, daily goals and quest entry point.
- Companion selection prototype with real-animal emoji placeholders, editable name, affection interaction and XP progress.
- Starter navigation for Companion, workouts, nutrition, quests and statistics.
- Water goal interaction and simple local in-memory XP progression.

> This is the first application foundation, not a finished release. The current prototype does not yet include persistent storage, real 3D assets, authentication, AI services, nutrition database, notifications, or production workout tracking.

## Run locally

Install Flutter (stable), then:

```bash
flutter pub get
flutter run
```

## Project direction

The planned architecture is an offline-first mobile app. Local profile and fitness records will be stored on-device; optional online AI features will be added behind explicit consent. Secrets and provider API keys must never be shipped in the mobile client.

### Planned milestones

1. App foundation and design system.
2. Onboarding, profile and local database.
3. Workout plans, exercise library and progress tracking.
4. Nutrition, macro diary, water and sleep.
5. Companion 3D studio, habitat and progression.
6. RPG quests, achievements and rewards.
7. Optional AI coach, voice and secure online services.
8. Accessibility, privacy, testing and Android/iOS release builds.

## Privacy principles

- Offline-first by default.
- No subscription or mandatory advertising.
- No cloud sync by default.
- Explain optional data sharing before enabling online AI features.
- Fitness guidance is informational and is not medical advice.
