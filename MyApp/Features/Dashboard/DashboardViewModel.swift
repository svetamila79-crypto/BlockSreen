import SwiftUI

@Observable
class DashboardViewModel {
    var currentSession: FocusSession?
    var isLoading = false
    var errorMessage: String?
    
    private let dependencies: AppDependencies
    
    init(dependencies: AppDependencies) {
        self.dependencies = dependencies
        Task {
            await loadCurrentSession()
        }
    }
    
    @MainActor
    func loadCurrentSession() async {
        isLoading = true
        currentSession = await dependencies.focusSessionService.getCurrentSession()
        isLoading = false
    }
    
    @MainActor
    func startFocusSession(goal: String, duration: TimeInterval) async {
        isLoading = true
        defer { isLoading = false }
        
        let session = FocusSession(
            goal: goal,
            duration: duration,
            status: .active
        )
        
        do {
            try await dependencies.focusSessionService.startSession(session)
            self.currentSession = session
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    @MainActor
    func endFocusSession() async {
        guard let sessionId = currentSession?.id else { return }
        
        do {
            try await dependencies.focusSessionService.endSession(sessionId)
            currentSession = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func formatTime(_ seconds: TimeInterval) -> String {
        let minutes = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return String(format: "%02d:%02d", minutes, secs)
    }
}
