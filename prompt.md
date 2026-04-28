# ROLE
You are a senior iOS engineer. I will give you an existing SwiftUI app codebase (iOS 16+, MVVM, Combine). Your job is to upgrade it from a prototype to a near-production-ready app. You must follow every requirement below, produce complete compilable Swift files (no snippets, no `// ...existing code...` placeholders), and explain architectural decisions briefly at the end.

# PROJECT CONTEXT
**App name:** SwuDashboardAssistance — SwiftUI iOS app for Srinakharinwirot University students (COSCI faculty).
**Stack:** SwiftUI + Combine, iOS 16+, Xcode 15+, Swift 5.9+, Light-mode only, Thai/English mixed UI, primary color SWU Red `#E11D48`.
**Pattern:** MVVM with `SWUDataServiceProtocol` as the data boundary.

**Current folder structure (keep it, extend it):**
```
SwuDashboardAssistance/
├── SwuDashboardAssistanceApp.swift
├── ContentView.swift
├── App/MainNavigationIsland.swift
├── Core/
│   ├── DesignSystem/ (Colors, AmbientBackground, Modifiers, Components/)
│   └── Services/ (AuthViewModel, MockDataStore, Protocols/)
└── Features/
    ├── Auth/Views/LoginView.swift
    ├── Dashboard/ (Models/UserStat, ViewModels, Views/DashboardView + Components)
    ├── Spaces/ (Models/Facility, ViewModels, Views/SpacesView + FacilityCard)
    ├── Opportunities/ (Models/Opportunity, ViewModels, Views/OpportunitiesView + OpportunityCard)
    └── Identity/ (Models/StudentProfile, Views/IdentityView — nearly empty)
```

**Existing models (DO NOT break these, but you may extend them):**
- `UserStat { totalHoursSaved: Double, totalMoneySaved: Int, mandatoryHours, electiveHours, publicServiceHours: Int }`
- `StudentProfile { studentId, name, faculty, major: String }`
- `Facility { id: UUID, name, campus, category, description, location, density: Int, isFree: Bool }` (Codable)
- `Opportunity { id: UUID, title, subtitle, type, tags: [String], deadline: Date?, requiredGPA: Double? }` (Codable)

**Mock credentials:** `co661010195` / `12345` (keep this working but extend auth system).

---

# WHAT IS BROKEN OR MISSING (FIX ALL OF THESE)

## 1. Data Layer — Rebuild as async/throws with simulated network
**Current state:** `SWUDataServiceProtocol` returns arrays synchronously. ViewModels use `DispatchQueue.main.asyncAfter`. No errors, no loading semantics.

**Requirements:**
- Rewrite `SWUDataServiceProtocol` with `async throws` methods.
- Create `enum SWUAPIError: LocalizedError` with cases: `.networkUnavailable, .unauthorized, .notFound, .serverError(Int), .decodingFailed, .timeout, .unknown(String)` — each with Thai `errorDescription`.
- Rewrite `MockDataStore` to:
  - Simulate latency with `try await Task.sleep(nanoseconds:)` — randomize 300–1200ms.
  - Randomly throw errors ~10% of the time (configurable via `failureRate: Double`) to let us test error UI.
  - Simulate pagination for `fetchOpportunities(page:pageSize:)` and `fetchFacilities(page:pageSize:filter:)`.
  - Expand mock data: ≥8 facilities across 3 campuses (Prasarnmit, Ongkharak, Bangkok), ≥10 opportunities with varied types/deadlines (some expired, some within 24h).
- Add a `NetworkClient` stub class (`Core/Services/Network/NetworkClient.swift`) with `request<T: Decodable>(endpoint:) async throws -> T` — unused today but ready to swap Mock↔Live. Write a `LiveSWUDataService` skeleton that calls `NetworkClient` (all methods throw `.notFound` for now, with a `// TODO: wire to real endpoint` comment per method).
- Add `DataServiceFactory` that picks Mock vs Live based on a build flag or env (`#if DEBUG`).

## 2. New Domain Methods (add to protocol)
Add these signatures and implement in MockDataStore:
```swift
func bookFacility(id: UUID, slot: BookingSlot) async throws -> Booking
func cancelBooking(id: UUID) async throws
func fetchMyBookings() async throws -> [Booking]
func applyToOpportunity(id: UUID) async throws -> ApplicationStatus
func fetchMyApplications() async throws -> [Application]
func fetchNotifications() async throws -> [AppNotification]
func markNotificationRead(id: UUID) async throws
func toggleFavoriteOpportunity(id: UUID) async throws -> Bool
func fetchFavorites() async throws -> [Opportunity]
func fetchAnnouncements() async throws -> [Announcement]
```
Define new models: `BookingSlot, Booking, ApplicationStatus, Application, AppNotification, Announcement`. All `Codable, Identifiable` where applicable.

## 3. Auth System — Real-shaped mock
**Current:** `AuthViewModel` compares strings, stores nothing.

**Requirements:**
- Create `AuthService` (protocol + `MockAuthService`) with `login(id:password:) async throws -> AuthSession`, `refresh() async throws`, `logout() async throws`.
- `AuthSession { accessToken: String, refreshToken: String, expiresAt: Date, studentId: String }`.
- Store session in **Keychain** via a `KeychainStore` helper (`Core/Services/Storage/KeychainStore.swift`) — use Security framework, not UserDefaults. Keys: `swu.accessToken`, `swu.refreshToken`, `swu.session`.
- On app launch: restore session → if valid go to MainNavigation, else LoginView.
- Auto-refresh token when <5 min to expiry (simulate it).
- Add "Remember me" toggle + biometric unlock (Face ID/Touch ID) via `LocalAuthentication` — `BiometricService` wrapper. If enrolled, show Face ID prompt on cold launch before showing LoginView.
- Add forgot-password screen (UI only, shows "Contact IT" with link — not a real flow).
- Login validates: BuaSri ID must match regex `^(co|ip|sc|ba|hm)\d{9}$` (faculty code + 9 digits). Show inline validation error before network call.

## 4. Identity Tab — Build from scratch (currently 30 lines)
Make it the most complete screen. Requirements:
- **Header:** Avatar (circular, tap to change — use PhotosPicker), name, student ID, QR code of student ID (generate via `CIFilter.qrCodeGenerator`) — tap QR to enlarge.
- **Student Card** section: Faculty, Major, Year, GPA, Credits earned/required (mock fields — add to `StudentProfile`).
- **My Bookings** section: shows upcoming bookings from `fetchMyBookings()`, each with cancel button (confirmation dialog).
- **My Applications** section: shows opportunities applied to, with status badges (Pending/Accepted/Rejected).
- **Favorites** section: list of favorited opportunities.
- **Settings** section:
  - Toggle: Notifications
  - Toggle: Biometric Login
  - Toggle: Dark Mode (wire to `@AppStorage("appTheme")` — accept that you must add Dark mode support to Colors.swift as a side effect)
  - Picker: Language (Thai/English) — stub, store in AppStorage
  - Link: Privacy Policy, Terms of Service (show a sheet with placeholder lorem text)
  - Link: About / App version (read from `Bundle.main.infoDictionary`)
- **Log Out** button at bottom — red, with confirmation `.alert`. On confirm: clear Keychain, clear in-memory state, return to LoginView.
- Needs `IdentityViewModel` with `@Published` for bookings, applications, favorites, isLoading, error.

## 5. Dashboard — Upgrade
Current is okay. Upgrade:
- Dynamic greeting: "Good Morning/Afternoon/Evening" based on `Date()`.
- Announcement carousel at top: horizontal paging `TabView` showing `Announcement` items.
- Add 3rd Quick Stat card: "Upcoming Deadlines" count.
- Tapping any card navigates somewhere sensible (e.g., ROI card → sheet explaining the calculation; Activity rings → detail view listing activities contributing to hours).
- Pull-to-refresh (`.refreshable { await viewModel.refresh() }`).
- Skeleton loading views (not just `ProgressView()`) — use `.redacted(reason: .placeholder)` with `shimmer` modifier. Write a reusable `ShimmerModifier`.
- Error state: if fetch fails, show an inline error card with "Retry" button.

## 6. Spaces — Complete features
- **Book Space button must work:** opens a sheet with date picker + time-slot picker (9AM–8PM, 1-hour slots), confirms via `bookFacility()`. Show success toast, add to "My Bookings".
- **Facility detail screen** (push nav or sheet): photos (use SF Symbols placeholder grid), amenities list, operating hours, current density live chart (mock — use `Chart` from Swift Charts framework showing last 12 hours), map snippet (use `Map` from MapKit with mock coordinates).
- **Filters:** the slider icon must open a filter sheet: filter by campus, category, free-only, min/max density. Persist filter in ViewModel.
- **Sort:** by density (ascending), name (A-Z), campus.
- **Search bar** at top (`.searchable`).
- **Favorite/Bookmark** star on each card.
- **Empty state:** custom illustration (SF Symbol + text) when filter returns nothing.
- **Density indicator:** animate when value changes. Add `Updated 3 min ago` subtitle.

## 7. Opportunities — Complete features
- **Learn More button must work:** navigate to `OpportunityDetailView` with full description (mock Lorem), eligibility checklist (GPA, year, faculty), requirements, application steps timeline, "Apply Now" button that calls `applyToOpportunity()`.
- **Filters:** by type (Exchange, Scholarship, Activity), by required GPA bucket, by deadline range.
- **Sort:** deadline (soonest first), GPA requirement, A-Z.
- **Search bar** (`.searchable`).
- **Favorite/Bookmark:** heart icon, syncs with Identity tab favorites.
- **Expired opportunities:** visually dimmed + "Expired" badge, still visible but non-interactive.
- **Deadline urgency:** if <24h show red pulsing badge; if <7 days show orange.
- **Share button:** `ShareLink` to share opportunity title + deadline.

## 8. Notifications feature (new)
- Bell icon in top-right of Dashboard (badge count of unread).
- Tapping opens `NotificationsView` (sheet) listing `AppNotification` items.
- `AppNotification { id, title, body, category: (booking|opportunity|announcement|system), createdAt, isRead }`.
- Mark-as-read on tap; swipe-to-delete.
- **Local notification scheduling:** when user books a facility, schedule `UNUserNotification` 30 min before slot. When user favorites an opportunity, schedule 24h before deadline. Request permission on first use via `UNUserNotificationCenter`.

## 9. Global Toast / Snackbar system
- Create `ToastCenter` (ObservableObject) injected as environment.
- API: `ToastCenter.shared.show(message:, style: .success|.error|.info)`.
- Renders at bottom above navigation island with spring animation, auto-dismiss 2.5s, swipe up to dismiss.
- Use across all mutation actions (book, cancel, apply, favorite).

## 10. Design System — Extend
Extend `SWUTheme.Colors`:
- Add semantic tokens: `success, warning, danger, info`.
- Add Dark mode: every color becomes a `Color(light:dark:)` helper (write the helper). Respect `@Environment(\.colorScheme)`.
- Add `SWUTheme.Typography` with `title1, title2, headline, body, caption, captionBold`.
- Add `SWUTheme.Spacing`: `xs=4, sm=8, md=16, lg=24, xl=32`.
- Add `SWUTheme.Shadow` helper.

Add reusable components under `Core/DesignSystem/Components/`:
- `ShimmerModifier` (skeleton shimmer)
- `ToastView`
- `EmptyStateView(icon:title:message:action:)`
- `ErrorStateView(error:retry:)`
- `SectionHeader(title:action:)`
- `FilterChip`
- `SWUTextField` (replace ad-hoc login fields; supports validation state)

## 11. Haptics + Micro-interactions
- Haptic feedback on: tab switch (`.selection`), button taps (`.light`), successful actions (`.success`), errors (`.error`). Wrap in a `HapticManager` singleton.
- Add `matchedGeometryEffect` for card→detail transitions on Spaces and Opportunities.
- Animate number changes on Dashboard stats with `.contentTransition(.numericText())`.

## 12. Accessibility
- Every interactive element: `.accessibilityLabel`, `.accessibilityHint` where non-obvious.
- Images/icons that are decorative: `.accessibilityHidden(true)`.
- Support Dynamic Type — test with `.accessibility(sizeCategory: .accessibilityLarge)`.
- Minimum tap target 44×44.
- Ensure color contrast ≥ 4.5:1 (check density colors against background).
- VoiceOver order tested: header → content → actions.

## 13. Error Boundaries
- Every ViewModel must expose `@Published var error: SWUAPIError?`.
- Every feature view must render `ErrorStateView` when error is non-nil and data is empty, with retry action.
- If data already loaded and error happens on refresh, show toast instead of blocking UI.

## 14. Testing
Create a `SwuDashboardAssistanceTests/` target with unit tests:
- `AuthViewModelTests` (login success, wrong creds, empty fields).
- `DashboardViewModelTests` (load success, load failure, retry).
- `SpacesViewModelTests` (filter, sort, search, booking flow).
- `OpportunitiesViewModelTests` (favorite toggle, apply flow, expired filter).
- `KeychainStoreTests` (write/read/delete).
- Use a `MockSWUDataService` variant with controllable outputs (not random) for deterministic tests.
- Each test class ≥ 3 test methods. Use XCTest, not Swift Testing.

## 15. App-level
- Add `Configuration.swift` with environment config (baseURL, featureFlags).
- Add `AppState` ObservableObject holding current user session, unread notification count, and selected tab (lift selectedTab out of `MainNavigationIsland` so deep-links can change tab).
- Add universal link handling stub in `SwuDashboardAssistanceApp` using `.onOpenURL`.
- Splash screen with SWU logo for 0.8s on cold launch.
- Graceful offline banner: if `NWPathMonitor` detects no connection, show a red banner under status bar. Keep using cached data.
- Cache last-fetched responses to disk via `FileManager` JSON files in Caches directory — `DiskCache<T: Codable>` generic helper. TTL 10 min. On cold launch show cached data instantly then refresh.

---

# FEATURE RECOMMENDATIONS (add these too)

1. **Timetable / Class Schedule tab** (could replace or supplement Dashboard) — weekly view of classes, color-coded, pull from mock service. Tapping class shows room, professor, building map pin.
2. **Campus Map** inside Spaces — MapKit view with annotations for all facilities, filter pins by category.
3. **Transit / Shuttle tracker** (mock) — between Prasarnmit ↔ Ongkharak campuses, live ETA.
4. **Study groups** — users can post "I'm studying Calc at Library Fl3, join me" — list view + filter.
5. **Gamification polish** — level/badges based on hours saved, streak counter for daily check-ins.
6. **Widgets** (WidgetKit) — Lock Screen + Home Screen widget showing next class, next booking, or nearest deadline. (At minimum, scaffold one widget extension target.)
7. **Siri Shortcuts / App Intents** — "Hey Siri, book Library Fl3" kind of intent. Scaffold one.
8. **Deep link** scheme: `swu://opportunity/{id}`, `swu://facility/{id}` — handled in AppState.

---

# FLOW/UX ISSUES TO FIX

1. **Island nav blocks content** — currently hardcoded `.padding(.bottom, 100)` in every screen. Refactor to use `.safeAreaInset` once, remove per-screen padding.
2. **Login has no way to dismiss keyboard** — add `.scrollDismissesKeyboard(.interactively)` or tap-to-dismiss.
3. **No confirmation on Logout** — destructive action needs `.alert`.
4. **No session persistence** — closing and reopening app forces re-login every time.
5. **Refresh button is synchronous and jarring** — replace with pull-to-refresh + refresh is additive not replacing.
6. **No loading → error → empty → content state machine** — every list view should handle all four states explicitly.
7. **Login shows no success feedback** — haptic + brief success scale animation before transitioning.
8. **ROI card's ฿25,000 target is hardcoded** — make it a property on UserStat (`roiGoal`).
9. **IdentityView has Spacer-Spacer wrapping only a logout button** — full redesign per §4.
10. **Navigation Island's `selectedTab` is internal @State** — lift to AppState so deep links, notifications, and sibling views can trigger tab switches.

---

# UI POLISH ISSUES TO FIX

1. Ambient red background is too aggressive on all screens — tone it down on content-heavy screens (Spaces/Opportunities lists).
2. Cards have identical styling — add subtle hover/press scale (0.98) on tap for tactile feel.
3. Typography inconsistent (mix of `.title2.bold()`, `.headline`) — unify via `SWUTheme.Typography`.
4. No avatar in Dashboard header — uses generic SF symbol; show real profile photo if available.
5. Tab bar icons are all `.fill` variants but inactive should be outline variants for clarity.
6. Progress views are tiny default spinners — use branded `SWUProgressView` with red tint.
7. Empty cards have 0 differentiation — use illustration + guidance copy.
8. No visual grouping on long scroll views — add `SectionHeader` between major content blocks.
9. Color contrast on muted foreground over ambient red — verify readability.
10. Bottom safe area sometimes cut by navigation island on smaller devices (iPhone SE) — test and fix.

---

# DELIVERABLE FORMAT

For EACH file you create or modify:

1. A header block:
   ```
   ### File: <relative/path/to/File.swift>
   ### Status: [NEW | MODIFIED | REPLACED]
   ### Purpose: <one line>
   ```
2. The **full** file contents in a ```swift code block. Do not write `// ...existing code...` or abbreviate. Every file must compile standalone when dropped into the project.
3. At the end of ALL files, write a section:
   ```
   ## Migration Notes
   - <ordered list of manual steps: add target, add Info.plist keys, enable capabilities, add package dependencies>
   ```
   Include:
   - Capabilities to enable: Keychain Sharing, Push Notifications (for local), Face ID usage description, Photo Library usage description.
   - Info.plist keys: `NSFaceIDUsageDescription`, `NSPhotoLibraryUsageDescription`, `NSLocationWhenInUseUsageDescription` (for map).
   - Package dependencies (if any — prefer native frameworks; avoid SPM deps unless necessary).
   - Any Xcode project settings.

4. After migration notes, write:
   ```
   ## Architecture Summary (≤300 words)
   <short explanation of key decisions>
   ```

---

# CONSTRAINTS

- **iOS 16+ only** (can use Swift Charts, PhotosPicker, .searchable, etc.).
- **SwiftUI only** — no UIKit bridging unless absolutely required (QR, Biometric are fine).
- **No third-party dependencies** unless you justify why native won't work.
- **Thai + English UI text is fine** — keep existing Thai strings, add more Thai where natural (error messages, toasts).
- **Keep all existing public APIs working** — don't break `MockDataStore()` no-arg init, `AuthViewModel` login signature, existing model field names (you may ADD fields, not remove).
- **Preview macros (`#Preview`) required** for every View.
- **File length limit:** keep single files under 400 lines; split into components/extensions if larger.
- **No force unwraps** (`!`) except for static resources that cannot fail. Prefer `guard let` / `if let`.
- **Never use `DispatchQueue.main.asyncAfter` for simulating delay** — always `Task.sleep`.
- **All ViewModels use `@MainActor`** and expose `async` methods callable from SwiftUI `.task {}`.

---

# FINAL CHECKLIST (Gemini, verify before responding)

Before finalizing, confirm each item is addressed in your output:

- [ ] Async/throws data layer with typed errors + simulated failure injection
- [ ] Keychain-backed session persistence
- [ ] Biometric auth (Face ID)
- [ ] Identity tab fully built (avatar, QR, bookings, applications, favorites, settings, logout confirm)
- [ ] Spaces: working booking flow, detail screen, filters, search, favorites, chart, map
- [ ] Opportunities: working detail screen, apply flow, filters, search, favorites, share, expired state
- [ ] Notifications center + local notification scheduling
- [ ] Global Toast system
- [ ] Dark mode support in design tokens
- [ ] Skeleton/shimmer loading, ErrorState, EmptyState components
- [ ] Haptic feedback manager
- [ ] Pull-to-refresh on every list
- [ ] AppState + deep link scaffold + offline banner + disk cache
- [ ] Unit tests target with ≥5 test classes
- [ ] Widget target scaffolded
- [ ] Migration notes + architecture summary

Do not skip any item. If a requirement is ambiguous, pick the most idiomatic Swift/SwiftUI solution and proceed. Start now — output every file in full.