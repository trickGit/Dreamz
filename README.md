# DUOPULSE

**Move. Track. Improve.**

DUOPULSE is a planned native iOS fitness tracking app designed to make it simple to record an entire fitness routine in one place. This repository currently contains project planning and documentation; the app is not implemented yet.

## Vision

A focused, premium-feeling companion that makes recording activity quick and reviewing progress clear, without unnecessary complexity.

## Planned V1

- Log strength training, running, walking, treadmill, cycling, elliptical and other cardio.
- Review workout history and basic progress statistics.
- Keep personal workout data locally on the device.

These are planned capabilities, not implemented features.

## Technology

Swift, SwiftUI, SwiftData, Swift Charts, SF Symbols and XCTest. Minimum iOS target: 17. Planned architecture: simplified MVVM with clear boundaries and minimal dependencies.

## Architecture

SwiftUI views present state and forward user actions to focused view models. Domain models describe activities and sessions. SwiftData provides local persistence; Swift Charts presents derived statistics. Details are documented in [docs/TECHNICAL.md](docs/TECHNICAL.md).

## Structure

- `docs/`: product, technical, design and roadmap documentation
- `AGENTS.md`: instructions for future coding agents
- `TASKS.md`: phased checklist
- `DECISIONS.md`: architecture decision records

The Xcode project and application source will be added in a later phase.

## Requirements and setup

Planned development environment: macOS Ventura 13.7.8, Xcode 15.2, Intel MacBook Pro (2017), 8 GB RAM. The app targets iOS 17. No setup or dependencies are currently required because this repository is documentation only. When the Xcode project exists, open it with Xcode and follow its build instructions.

## Roadmap

1. Repository and documentation
2. Visual design and prototypes
3. Xcode project and technical foundation
4. Main features
5. Testing and refinement
6. V1 release

See [docs/ROADMAP.md](docs/ROADMAP.md) and [TASKS.md](TASKS.md).

## Status

Planning and repository organization. No iOS app, Xcode project, or product features have been implemented.

## Future possibilities

Potential later exploration includes additional activity types, richer trends, and optional data integrations. These are not V1 commitments and require product decisions.
