# Technical Plan

## Platform and tools

Native iOS, Swift, SwiftUI, SwiftData, Swift Charts, SF Symbols and XCTest. Minimum deployment target: iOS 17. The stated development environment is macOS Ventura 13.7.8 with Xcode 15.2 on a 2017 Intel MacBook Pro with 8 GB RAM. Keep builds and dependencies lightweight.

## Architecture

Use a simplified MVVM organization. SwiftUI views render state and forward user intent; focused view models coordinate presentation logic; domain types express workout concepts; persistence access stays behind small, testable boundaries. Add abstractions only when they solve a concrete problem.

## Planned data concepts

- ActivityType: strength, run, walk, treadmill, cycling, elliptical, other.
- WorkoutSession: stable identifier, activity type, start date/time, optional duration, notes, and activity-specific values.
- Strength details: exercise entries with sets/repetitions and optional load, subject to UX decisions.
- Cardio details: optional duration and suitable distance or intensity values.

These are conceptual models, not finalized schemas. Avoid forcing irrelevant fields onto every activity.

## Persistence

Use SwiftData for local persistence. Define deletion/edit behavior, model migrations, and measurement units before implementation. No backend, account, or sync system is planned for V1.

## Design system

Follow native SwiftUI patterns, SF Symbols, adaptive light/dark appearance, and the starting palette in `DESIGN.md`. Use semantic colors where possible so contrast adapts to appearance.

## Testing

Use XCTest for domain rules, view-model behavior, persistence behavior, and critical flows. Keep tests deterministic and avoid unnecessary frameworks. Validate supported iOS deployment behavior in Xcode 15.2.
