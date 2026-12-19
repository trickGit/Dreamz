# Instructions for AI coding agents

Before significant changes, read `README.md`, `docs/PRD.md`, `docs/TECHNICAL.md` and `TASKS.md`.

- Respect the documented DUOPULSE product scope and distinguish planned work from implemented work.
- Prefer simple, maintainable SwiftUI code and avoid unnecessary abstractions or dependencies.
- Explain important decisions, work incrementally, and avoid modifying unrelated files.
- Consider the Intel MacBook Pro (2017) with 8 GB RAM and Xcode 15.2 when choosing tools and workflows.
- Preserve local-first V1. Never introduce a backend, accounts, authentication, cloud synchronization, social, AI, or Apple Health features without explicit approval.
- Follow the PRD business rules: Monday–Sunday weeks, goals count activities, double-activity days are local-date classifications, rest is normal, optional fields do not block saving, past dates are allowed, and activities are editable/deletable.
- Use the device's local calendar/time zone for date calculations and test boundary cases.
- Do not create application source or an Xcode project unless the task explicitly asks for that phase.
