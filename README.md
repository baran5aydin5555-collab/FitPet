# FitPet 🐾

A mobile-first fitness companion app built with Flutter. Your training progress helps your animal companion grow alongside you.

## Implemented foundation

- Flutter mobile app shell with premium dark-purple styling and light/dark theme switching.
- Four-step first-run onboarding: welcome, real-animal Companion selection, names, and fitness goal.
- Local persistence for onboarding profile, Companion selection/name, theme, XP and water counter.
- Home dashboard with Companion panel, weekly activity preview, daily goals and quest entry point.
- Starter navigation for Companion, workouts, nutrition, quests and statistics.
- GitHub Actions workflow for Flutter analysis and widget tests.

## Current scope and limitations

This is an early working foundation, not a finished release. The current Companion artwork uses emoji placeholders rather than production 3D assets. Email/password authentication, encrypted database storage, workout logging, nutrition database, sleep tracking, notifications, AI services, data export and Android/iOS release builds are not implemented yet.

## Run locally

Install Flutter stable, then run:

```bash
flutter pub get
flutter run
```

## Planned milestones

1. App foundation, onboarding and local preferences.
2. Profile editing and secure local database.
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
- Never ship provider API keys in the mobile client.


## Product roadmap

The approved 27-feature plan, phased delivery order, product principles, and definition of done are maintained in [ROADMAP.md](ROADMAP.md).
