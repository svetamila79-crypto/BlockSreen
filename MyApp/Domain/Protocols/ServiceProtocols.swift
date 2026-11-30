import Foundation

// MARK: - Screen Time Authorization Service

protocol ScreenTimeAuthorizationService {
    func requestAuthorization() async -> Bool
    func isAuthorized() -> Bool
    func revokeAuthorization() async throws
}

// MARK: - App Blocking Service

protocol AppBlockingService {
    func blockApplications(_ apps: [AppIdentifier], until: Date) async throws
    func unblockApplications(_ apps: [AppIdentifier]) async throws
    func areApplicationsBlocked(_ apps: [AppIdentifier]) async -> Bool
}

// MARK: - Focus Session Service

protocol FocusSessionLifecycle {
    func startSession(_ session: FocusSession) async throws
    func endSession(_ id: UUID) async throws
    func getCurrentSession() async -> FocusSession?
}

protocol FocusSessionService: FocusSessionLifecycle {
    func pauseSession(_ id: UUID) async throws
    func resumeSession(_ id: UUID) async throws
}

// MARK: - Focus Schedule Service

protocol FocusScheduleService {
    func createSchedule(_ schedule: FocusSchedule) async throws
    func updateSchedule(_ schedule: FocusSchedule) async throws
    func deleteSchedule(_ id: UUID) async throws
    func listSchedules() async -> [FocusSchedule]
    func getSchedule(_ id: UUID) async -> FocusSchedule?
}

// MARK: - Assistant Service

protocol AssistantService {
    func isAvailable() async -> Bool
    func processUserRequest(_ input: String) async throws -> AssistantResponse
    func registerTool(_ tool: AgentTool)
}

// MARK: - User Preferences Service

protocol UserPreferencesService {
    func getPreference<T: Decodable>(_ key: String, type: T.Type) -> T?
    func setPreference<T: Encodable>(_ key: String, value: T) async throws
    func getDefaultFocusDuration() -> TimeInterval
    func setDefaultFocusDuration(_ duration: TimeInterval) async throws
}

// MARK: - Focus History Service

protocol FocusHistoryService {
    func recordSession(_ session: FocusSession) async throws
    func getSessionsForPeriod(_ period: DateInterval) async -> [FocusSession]
    func getTotalFocusTime(_ period: DateInterval) async -> TimeInterval
    func getCompletionRate(_ period: DateInterval) async -> Double
}

// MARK: - Agent Tool

protocol AgentTool {
    var name: String { get }
    var description: String { get }
    func execute(with arguments: [String: String]) async throws -> String
}
