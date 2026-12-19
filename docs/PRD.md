# Product Requirements: DUOPULSE

## Purpose

Help people quickly record and review their fitness routine in one place. The intended experience is simple, focused, and premium, with workout entry taking priority over social features or complex coaching.

## Target experience

A user can choose an activity, record its relevant details, save a session, and later review history and basic progress. The app is planned for native iOS and local-first personal use.

## V1 scope

Planned activities: strength training, running, walking, treadmill, cycling, elliptical, and other cardio. Planned capabilities: record sessions, browse workout history, and view basic statistics. No feature is implemented yet.

## Main screens (planned)

- Home/dashboard: entry points to start or record activity and a concise overview.
- Activity logging: activity-specific session details.
- History: chronological saved sessions and detail view.
- Statistics: simple trends derived from local records.
- Settings: limited app preferences, if needed for V1.

## Business rules to resolve during design

- Each saved session has an activity type and date/time.
- Activity-specific measurements should be optional where not relevant.
- Users should be able to correct or remove their own records.
- Statistics must be derived from recorded data and clearly handle empty history.
- Data is stored locally for V1; sync and accounts are out of scope without explicit approval.

## Quality goals

Fast entry, clear accessibility and readable typography, native interaction patterns, light and dark appearance, reliable local persistence, and responsive performance on supported devices.
