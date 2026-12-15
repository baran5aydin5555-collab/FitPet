# FitPet Product Roadmap

All 27 feature groups below were approved by the product owner on 2026-12-15. The implementation is intentionally phased so the app remains stable, useful offline, and safe as capabilities grow.

## Product principles
- Mobile-first Flutter app; offline-first and local-first data ownership.
- Preserve existing onboarding, profile, workout, meal, water, sleep, XP, and Companion data during migrations.
- No subscription or forced advertising; optional one-time donation only.
- Fitness and nutrition guidance is educational, not medical advice. Avoid unsafe calorie targets, overtraining incentives, or shame/punishment mechanics.
- Never ship private API keys in the mobile client. AI, social, image analysis, and cloud services must use secure, consent-based backends.
- Companion bond never decays because a user rests or misses a day.
- Build real functionality before decorative placeholders; clearly label integrations that need external permissions or services.

## Delivery order

### Phase 1 — Fitness foundation
1. Smart workout builder: goal, experience, available equipment, time, and training history inputs; editable generated plans.
2. Live workout mode: exercise sequence, sets, reps, load, rest timer, pause/resume, and safe session completion.
3. Exercise library: searchable exercise catalogue, instructions, muscles worked, equipment, and accessibility-friendly media slots.
4. Workout history: durable dated sessions and weekly/monthly summaries.
5. Personal records: detect best performance from logged sessions, with transparent record rules.
6. Muscle map: show volume by muscle group based on completed logged sets, not guessed activity.

### Phase 2 — Health and recovery
7. Nutrition assistant: meal diary and macro totals with editable estimates.
8. Food photo analysis: opt-in estimate workflow; user confirms foods and portions before saving. Requires a secure inference service.
9. Water tracking: flexible personal target and daily history.
10. Sleep tracking: manual logging first; optional Health Connect / Apple Health integration only with permission.
11. Recovery: rest-day suggestions based on training history and user feedback; no medical diagnosis.
12. Daily health summary: combine workouts, nutrition, water, and sleep with clear missing-data states.

### Phase 3 — Companion world
13. Realistic 3D Companion: replace emoji placeholder with optimized, licensed 3D assets and a mobile-friendly renderer.
14. Living habitat: environment, lighting, ambient animation, and day/night presentation.
15. Growth stages: transparent progression tied to sustainable habits, with no decay or punishment.
16. Character and mood: expressive states driven by interactions and positive engagement, not guilt.
17. Touch interactions: pet, play, and care interactions with accessible alternatives.
18. Adventure system: optional story missions and discoveries.
19. Habitat customization: earned decorations and user-controlled layout.
20. Animal collection: species catalogue, unlock rules, and distinct habitats/animations.

### Phase 4 — RPG and community
21. Seasons: time-bounded optional content with earnable rewards.
22. Achievement collection: milestones based on real recorded actions.
23. Friends: consent-based profiles, blocking, and privacy controls.
24. Cooperative quests: shared goals with fair participation and no pressure.
25. Leagues: opt-in, privacy-aware leaderboards; no public exposure by default.
26. Quest chains: multi-step story objectives.
27. Reward shop: cosmetic rewards using earned in-app currency; no pay-to-win.

### Phase 5 — Release quality
- Add automated unit/widget tests for every new feature and migration.
- Accessibility, localization, performance, battery, and offline testing.
- Security review, privacy disclosures, data export/delete, and backup/restore.
- Verify Android builds on physical devices before release; iOS build and TestFlight validation separately.

## Current baseline
- Flutter app with onboarding, local preferences, workout and meal records, water and sleep entries, XP, Companion selection, and dashboard.
- Current Companion is still an emoji placeholder; no production 3D model, habitat engine, AI service, cloud account, photo analysis, wearable integration, or social backend is shipped.
- Existing local storage is SharedPreferences. Before expanding history, migrate to a structured local database with a versioned, tested migration that preserves current values.
- Weekly activity and Companion bond were recently made data-driven; validate through CI and device testing before distributing a new APK.

## Definition of done
A feature is complete only when its UI, persisted data, empty/error states, accessibility, tests, and offline behavior are implemented. External services and hardware integrations must be clearly marked optional and must not be simulated as live functionality.
