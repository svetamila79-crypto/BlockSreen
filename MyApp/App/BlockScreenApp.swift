import SwiftUI

@main
struct BlockScreenApp: App {
    @StateObject private var sessions = FocusSessionStore()

    var body: some Scene {
        WindowGroup {
            DashboardView(sessions: sessions)
        }
    }
}
