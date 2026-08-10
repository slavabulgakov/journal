# Journal

Journal is a native iOS journaling application built with **SwiftUI**, **UIKit** and **Core Data**.

The app focuses on capturing and organizing structured notes, attachments, custom fields, and imported content while keeping the experience fast on device and synchronized through **CloudKit**.

## Architecture

The app follows **MVVM + Coordinator** pattern:

- **Coordinators** manage navigation and routing logic, decoupled from views and view models
- **ViewModels** handle presentation logic, state, and side effects
- **Views** are pure SwiftUI components bound to view models, keeping UI code focused on layout and binding

The codebase is organized around a modular app shell with explicit dependency registration in `MainModule`, a service locator for composition, and coordinator-driven navigation rooted in `RootCoordinator`.

At the data layer, the app uses `NSPersistentContainer` / `NSPersistentCloudKitContainer` behind `PersistentContainerProvider`, with dedicated services for persistence setup, history processing, sync monitoring, duplicate cleanup, and background context work. This keeps Core Data and CloudKit concerns out of view code and makes synchronization behavior easier to reason about.

On the UI side, the project is primarily **SwiftUI**, with targeted **UIKit** interop where platform APIs require it, such as scene lifecycle management, navigation hosting, screenshots, share extension handling, and system integrations.

## Technologies

- **SwiftUI** for the main UI layer
- **Core Data** for local persistence
- **CloudKit** via `NSPersistentCloudKitContainer` for sync
- **Combine** and Swift concurrency (`async`/`await`, `Task`, `actor`) for event handling and background workflows
- **Sentry** for crash reporting and in-app user feedback
- iOS extensions for **Share Extension** and **Call Directory** integration
- GitHub Actions for repository backup automation

## Interesting technical decisions

- **Persistent history tracking for sync:** the app processes Core Data history transactions to merge remote changes by author, which helps keep multiple writers in sync without pushing merge logic into UI code.
- **Dedicated duplicate elimination flow:** On first launch, the app seeds a prefilled database with example notes and custom fields so new users can immediately see the app in action and learn its features. When the same user opens the app on a second device, CloudKit syncs those prefilled records — causing duplicates alongside the copies already seeded on the new device. To handle this, the project includes a background deduplication service that detects and removes duplicates by watching persistent history transactions and CloudKit event notifications.
- **Coordinator-based navigation with SwiftUI screens:** this keeps routing decisions centralized while still allowing most features to be implemented as focused SwiftUI views and view models.
- **Platform integrations as first-class features:** importing external content, share sheet flows, feedback capture with optional screenshots, and phone number call-directory support are all integrated into the app architecture instead of treated as one-off utilities.
