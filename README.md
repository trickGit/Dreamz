# DUOPULSE

**Move. Track. Improve.**

DUOPULSE is a planned native iOS fitness tracker for recording and understanding strength training and cardio in one simple place: **“Your entire fitness routine, in one place.”** It is a personal project and a practical opportunity to build Swift and iOS development skills.

## V1 at a glance

The planned first version includes a weekly home overview and activity goal, quick logging for strength and cardio, editable chronological history, real-data statistics, and basic preferences. Supported cardio includes running, walking, treadmill, cycling, elliptical, and other. Strength sessions can cover multiple muscle groups.

The first vertical increment is implemented: local persistence of strength and cardio activities, a grouped history with filters, detail, editing and confirmed deletion. Home overview and statistics are still planned for later increments.

## Product principles

Simple, consistent, premium native iOS experience. The app is local-first. Weekly progress runs Monday through Sunday and counts activities. A double-activity day classifies a local calendar date containing both strength and cardio; it is not an extra activity. Rest is normal.

## Planned technology

Swift, SwiftUI, SwiftData, Swift Charts, SF Symbols and XCTest, organized with simplified MVVM. Minimum target: iOS 17. The development environment is Xcode 15.2 on macOS Ventura 13.7.8, Intel MacBook Pro (2017), 8 GB RAM.

## Documentation

- `docs/PRD.md`: V1 screens, fields, scope and business rules
- `docs/TECHNICAL.md`: architecture, data concepts, persistence and testing
- `docs/DESIGN.md`: visual direction and initial palette
- `docs/ROADMAP.md`: project phases
- `TASKS.md`: actionable checklist
- `DECISIONS.md`: recorded product and architecture decisions
- `AGENTS.md`: guidance for future AI coding sessions

The Xcode project `DUOPULSE.xcodeproj` exists and is grouped into `App`, `Domain`, `Persistence` and `Features`, with a `DUOPULSETests` XCTest target. Open it with Xcode 15.2, select the `DUOPULSE` scheme and an iPhone simulator running iOS 17. The V1 build targets iPhone only.

## Out of scope for V1

Backend, accounts, authentication, cloud sync, social features, AI and Apple Health integration are excluded unless explicitly approved. Possible future work must remain separate from V1 commitments; see the roadmap and decisions log.
