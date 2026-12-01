import FamilyControls
import Foundation

// MARK: - Focus Session State

enum FocusSessionStatus: Codable, Equatable {
    case idle
    case starting
    case active
    case onBreak
    case ending
    case completed
    case failed(String)
}

// MARK: - Focus Session Model

struct FocusSession: Identifiable, Codable, Equatable {
    let id: UUID
    let goal: String?
    let startTime: Date
    let duration: TimeInterval
    let blockedApps: [AppIdentifier]
    let activitySelection: FamilyActivitySelection?
    var status: FocusSessionStatus
    var breakEndTime: Date?
    
    var endTime: Date { startTime.addingTimeInterval(duration) }

    var remainingTime: TimeInterval { max(0, endTime.timeIntervalSinceNow) }
    
    var isActive: Bool {
        status == .active
    }
    
    var isCompleted: Bool {
        status == .completed || remainingTime <= 0
    }
    
    init(
        id: UUID = UUID(),
        goal: String? = nil,
        startTime: Date = Date(),
        duration: TimeInterval,
        blockedApps: [AppIdentifier] = [],
        activitySelection: FamilyActivitySelection? = nil,
        status: FocusSessionStatus = .idle
    ) {
        self.id = id
        let trimmedGoal = goal?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        self.goal = trimmedGoal.isEmpty ? nil : trimmedGoal
        self.startTime = startTime
        self.duration = duration
        self.blockedApps = blockedApps
        self.activitySelection = activitySelection
        self.status = status
    }
}

// MARK: - Focus Schedule Model

struct FocusSchedule: Identifiable, Codable, Equatable {
    let id: UUID
    let goal: String
    let duration: TimeInterval
    let blockedApps: [AppIdentifier]
    let recurrence: RecurrenceRule?
    var isActive: Bool
    var createdAt: Date
    
    init(
        id: UUID = UUID(),
        goal: String,
        duration: TimeInterval,
        blockedApps: [AppIdentifier] = [],
        recurrence: RecurrenceRule? = nil,
        isActive: Bool = true,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.goal = goal
        self.duration = duration
        self.blockedApps = blockedApps
        self.recurrence = recurrence
        self.isActive = isActive
        self.createdAt = createdAt
    }
}

// MARK: - Recurrence Rule

enum RecurrenceRule: Codable, Equatable {
    case daily
    case weekdays
    case weekends
    case custom([Weekday])
}

enum Weekday: String, Codable, CaseIterable {
    case monday = "Monday"
    case tuesday = "Tuesday"
    case wednesday = "Wednesday"
    case thursday = "Thursday"
    case friday = "Friday"
    case saturday = "Saturday"
    case sunday = "Sunday"
}

// MARK: - App Identifier

struct AppIdentifier: Identifiable, Codable, Equatable, Hashable {
    let id: String
    let name: String
    let bundleIdentifier: String
    
    init(id: String, name: String, bundleIdentifier: String) {
        self.id = id
        self.name = name
        self.bundleIdentifier = bundleIdentifier
    }
}

// MARK: - Assistant Response

struct AssistantResponse: Equatable {
    let message: String
    let toolsToExecute: [AgentToolInvocation]
}

// MARK: - Agent Tool Invocation

struct AgentToolInvocation: Equatable {
    let toolName: String
    let arguments: [String: String]
}

// MARK: - User Preferences

struct UserPreferences: Codable {
    static let durationMinutesKey = "defaultFocusDurationMinutes"
    static let initialMinutes = 25.0
    static let minuteRange = 5.0...120.0
    static let minuteStep = 5.0

    var defaultFocusDuration: TimeInterval = initialMinutes * 60
    var allowNotifications: Bool = true
    var soundEnabled: Bool = true
    var darkModeEnabled: Bool = false
    var selectedAppGroups: [FocusSchedule] = []
}
