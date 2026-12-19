# Architecture Decision Records

Record significant product and technical decisions here. For each entry include date, status, context, decision, and consequences. New proposals should be marked Proposed until accepted.

## Accepted baseline decisions

### ADR-001: Native iOS with SwiftUI
- **Status:** Accepted
- **Context:** The product is a focused iOS fitness tracker.
- **Decision:** Plan a native Swift and SwiftUI application targeting iOS 17 or later.
- **Consequences:** Use Apple platform capabilities and validate compatibility with the stated Xcode 15.2 environment.

### ADR-002: Local-first V1 persistence
- **Status:** Accepted
- **Context:** V1 should remain simple and lightweight.
- **Decision:** Plan SwiftData for on-device persistence; do not introduce backend or authentication without explicit approval.
- **Consequences:** Sync and account features remain outside the current scope.

### ADR-003: Simplified MVVM
- **Status:** Accepted
- **Context:** The app needs a maintainable structure without excess architecture.
- **Decision:** Use a lightweight MVVM approach with focused boundaries.
- **Consequences:** Add abstractions only when justified by concrete needs.
