# BlockScreen — Architecture

## Overview

BlockScreen is a native iOS application designed with a modular, protocol-based architecture to support incremental development and easy testing.

## Directory Structure

```
BlockScreen/
├── MyApp/
│   ├── App/
│   │   └── BlockScreenApp.swift
│   ├── Features/
│   │   ├── Dashboard/
│   │   ├── FocusSession/
│   │   ├── Assistant/
│   │   ├── AppSelection/
│   │   ├── Schedules/
│   │   ├── Statistics/
│   │   └── Settings/
│   ├── Domain/
│   │   ├── Models/
│   │   ├── Protocols/
│   │   └── Services/
│   │       ├── ScreenTime/
│   │       ├── Focus/
│   │       ├── Scheduling/
│   │       ├── AI/
│   │       ├── Speech/
│   │       ├── Persistence/
│   │       └── Notifications/
│   ├── Shared/
│   │   ├── Utilities/
│   │   ├── Helpers/
│   │   └── Extensions/
│   └── Resources/
│       └── Assets/
├── BlockScreenTests/
└── docs/
    ├── AppleAPIResearch.md
    ├── Architecture.md
    ├── DevelopmentPlan.md
    ├── Progress.md
    └── README.md
```

## Core Models

### FocusSession
Represents an active or scheduled focus session.

```swift
struct FocusSession: Identifiable {
    let id: UUID
    let goal: String
    let startTime: Date
    let duration: TimeInterval
    let blockedApps: [AppIdentifier]
    let status: FocusSessionStatus
    var remainingTime: TimeInterval { /* calculated */ }
}

enum FocusSessionStatus {
    case idle
    case starting
    case active
    case onBreak
    case ending
    case completed
    case failed
}
```

### FocusSchedule
Represents a scheduled focus session (one-time or recurring).

```swift
struct FocusSchedule: Identifiable {
    let id: UUID
    let goal: String
    let duration: TimeInterval
    let blockedApps: [AppIdentifier]
    let recurrence: RecurrenceRule?
    let isActive: Bool
}

enum RecurrenceRule {
    case daily
    case weekdays
    case custom([Weekday])
}
```

## Service Abstractions

### ScreenTimeAuthorizationService
Manages FamilyControls authorization.

```swift
protocol ScreenTimeAuthorizationService {
    func requestAuthorization() async -> Bool
    func isAuthorized() -> Bool
    func revokeAuthorization() async
}
```

### AppBlockingService
Applies and removes application restrictions.

```swift
protocol AppBlockingService {
    func blockApplications(_ apps: [AppIdentifier], until: Date) async throws
    func unblockApplications(_ apps: [AppIdentifier]) async throws
    func areApplicationsBlocked(_ apps: [AppIdentifier]) async -> Bool
}
```

### FocusSessionService
Manages focus session lifecycle.

```swift
protocol FocusSessionService {
    func startSession(_ session: FocusSession) async throws
    func endSession(_ id: UUID) async throws
    func pauseSession(_ id: UUID) async throws
    func resumeSession(_ id: UUID) async throws
    func getCurrentSession() async -> FocusSession?
}
```

### FocusScheduleService
Manages focus schedules.

```swift
protocol FocusScheduleService {
    func createSchedule(_ schedule: FocusSchedule) async throws
    func updateSchedule(_ schedule: FocusSchedule) async throws
    func deleteSchedule(_ id: UUID) async throws
    func listSchedules() async -> [FocusSchedule]
}
```

### AssistantService
Provides natural language interaction via Foundation Models.

```swift
protocol AssistantService {
    func isAvailable() async -> Bool
    func processUserRequest(_ input: String) async throws -> AssistantResponse
    func registerTool(_ tool: AgentTool)
}

struct AssistantResponse {
    let message: String
    let toolsToExecute: [AgentToolInvocation]
}
```

### UserPreferencesService
Manages user settings and preferences.

```swift
protocol UserPreferencesService {
    func getPreference<T>(_ key: String) -> T?
    func setPreference<T>(_ key: String, value: T) async throws
    func getDefaultFocusDuration() -> TimeInterval
    func setDefaultFocusDuration(_ duration: TimeInterval) async throws
}
```

### FocusHistoryService
Tracks completed focus sessions and usage statistics.

```swift
protocol FocusHistoryService {
    func recordSession(_ session: FocusSession) async throws
    func getSessionsForPeriod(_ period: DateInterval) async -> [FocusSession]
    func getTotalFocusTime(_ period: DateInterval) async -> TimeInterval
    func getCompletionRate(_ period: DateInterval) async -> Double
}
```

## Dependency Injection

Use constructor injection for all services.

```swift
struct AppDependencies {
    let screenTimeAuthService: ScreenTimeAuthorizationService
    let appBlockingService: AppBlockingService
    let focusSessionService: FocusSessionService
    let focusScheduleService: FocusScheduleService
    let assistantService: AssistantService
    let userPreferencesService: UserPreferencesService
    let focusHistoryService: FocusHistoryService
}
```

## State Management

Use `@Observable` for view state and SwiftData for persistent state.

**View State (Transient):**
- Current screen
- UI form inputs
- Loading states
- Error states

**Application State (Persistent):**
- Focus sessions
- Schedules
- User preferences
- Focus history

## Testing Strategy

1. **Unit Tests:** Test service implementations with mock dependencies
2. **Integration Tests:** Test service interactions
3. **UI Tests:** Test views with mock services

Use protocol-based design to enable easy mocking.

## Phases Alignment

- **Phase 1:** Establish foundation, basic dashboard
- **Phase 2:** Implement ScreenTimeAuthorizationService, AppBlockingService
- **Phase 3:** Implement FocusSessionService
- **Phase 4:** Add scheduling and extensions
- **Phase 5:** Implement AssistantService
- **Phase 6:** Add AI, voice, statistics
- **Phase 7:** Prepare distribution
