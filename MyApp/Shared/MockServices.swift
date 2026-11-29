import Foundation

class MockScreenTimeAuthService: ScreenTimeAuthorizationService {
    var isAuthorizedValue = false
    
    func requestAuthorization() async -> Bool {
        isAuthorizedValue = true
        return true
    }
    
    func isAuthorized() -> Bool {
        isAuthorizedValue
    }
    
    func revokeAuthorization() async throws {
        isAuthorizedValue = false
    }
}

class MockAppBlockingService: AppBlockingService {
    var blockedApps: Set<String> = []
    
    func blockApplications(_ apps: [AppIdentifier], until: Date) async throws {
        for app in apps {
            blockedApps.insert(app.bundleIdentifier)
        }
    }
    
    func unblockApplications(_ apps: [AppIdentifier]) async throws {
        for app in apps {
            blockedApps.remove(app.bundleIdentifier)
        }
    }
    
    func areApplicationsBlocked(_ apps: [AppIdentifier]) async -> Bool {
        apps.allSatisfy { blockedApps.contains($0.bundleIdentifier) }
    }
}

class MockFocusSessionService: FocusSessionService {
    var currentSession: FocusSession?
    
    func startSession(_ session: FocusSession) async throws {
        var updatedSession = session
        updatedSession.status = .active
        currentSession = updatedSession
    }
    
    func endSession(_ id: UUID) async throws {
        guard currentSession?.id == id else { return }
        currentSession?.status = .completed
    }
    
    func pauseSession(_ id: UUID) async throws {
        guard currentSession?.id == id else { return }
        currentSession?.status = .onBreak
    }
    
    func resumeSession(_ id: UUID) async throws {
        guard currentSession?.id == id else { return }
        currentSession?.status = .active
    }
    
    func getCurrentSession() async -> FocusSession? {
        currentSession
    }
}

class MockFocusScheduleService: FocusScheduleService {
    var schedules: [FocusSchedule] = []
    
    func createSchedule(_ schedule: FocusSchedule) async throws {
        schedules.append(schedule)
    }
    
    func updateSchedule(_ schedule: FocusSchedule) async throws {
        if let index = schedules.firstIndex(where: { $0.id == schedule.id }) {
            schedules[index] = schedule
        }
    }
    
    func deleteSchedule(_ id: UUID) async throws {
        schedules.removeAll { $0.id == id }
    }
    
    func listSchedules() async -> [FocusSchedule] {
        schedules
    }
    
    func getSchedule(_ id: UUID) async -> FocusSchedule? {
        schedules.first { $0.id == id }
    }
}

class MockAssistantService: AssistantService {
    func isAvailable() async -> Bool {
        true
    }
    
    func processUserRequest(_ input: String) async throws -> AssistantResponse {
        AssistantResponse(message: "I understood: \(input)", toolsToExecute: [])
    }
    
    func registerTool(_ tool: AgentTool) {
    }
}

class MockUserPreferencesService: UserPreferencesService {
    var preferences: [String: Any] = [:]
    
    func getPreference<T: Decodable>(_ key: String, type: T.Type) -> T? {
        preferences[key] as? T
    }
    
    func setPreference<T: Encodable>(_ key: String, value: T) async throws {
        preferences[key] = value
    }
    
    func getDefaultFocusDuration() -> TimeInterval {
        preferences["defaultFocusDuration"] as? TimeInterval ?? 25 * 60
    }
    
    func setDefaultFocusDuration(_ duration: TimeInterval) async throws {
        preferences["defaultFocusDuration"] = duration
    }
}

class MockFocusHistoryService: FocusHistoryService {
    var sessions: [FocusSession] = []
    
    func recordSession(_ session: FocusSession) async throws {
        sessions.append(session)
    }
    
    func getSessionsForPeriod(_ period: DateInterval) async -> [FocusSession] {
        sessions.filter { period.contains($0.startTime) }
    }
    
    func getTotalFocusTime(_ period: DateInterval) async -> TimeInterval {
        await getSessionsForPeriod(period).reduce(0) { $0 + $1.duration }
    }
    
    func getCompletionRate(_ period: DateInterval) async -> Double {
        let sessionsInPeriod = await getSessionsForPeriod(period)
        guard !sessionsInPeriod.isEmpty else { return 0 }
        let completed = sessionsInPeriod.filter { $0.status == .completed }.count
        return Double(completed) / Double(sessionsInPeriod.count)
    }
}

func createMockDependencies() -> AppDependencies {
    AppDependencies(
        screenTimeAuthService: MockScreenTimeAuthService(),
        appBlockingService: MockAppBlockingService(),
        focusSessionService: MockFocusSessionService(),
        focusScheduleService: MockFocusScheduleService(),
        assistantService: MockAssistantService(),
        userPreferencesService: MockUserPreferencesService(),
        focusHistoryService: MockFocusHistoryService()
    )
}
