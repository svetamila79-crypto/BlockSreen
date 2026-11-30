import SwiftUI
import Combine

struct DashboardView: View {
    @ObservedObject var sessions: FocusSessionStore
    @Environment(\.scenePhase) private var scenePhase
    private let clock = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        Group {
            if let session = sessions.currentSession {
                ActiveTimerView(session: session) { sessions.endSession(session.id) }
                    .onReceive(clock) { _ in sessions.expireIfNeeded() }
            } else {
                dashboard
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { sessions.refresh() }
        }
        .alert("Focus session", isPresented: Binding(
            get: { sessions.recoveryMessage != nil },
            set: { if !$0 { sessions.recoveryMessage = nil } }
        )) {
            Button("OK") { sessions.recoveryMessage = nil }
        } message: {
            Text(sessions.recoveryMessage ?? "")
        }
    }

    private var dashboard: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Header
                VStack(alignment: .leading, spacing: 4) {
                    Text("BlockScreen")
                        .font(.title2)
                        .fontWeight(.bold)
                    Text("AI-Powered Focus Assistant")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(.systemGray6))
                
                ScrollView {
                    VStack(spacing: 16) {
                        // Start Focus Session Card
                        VStack(spacing: 12) {
                            Text("Ready to focus?")
                                .font(.headline)
                            NewSessionView(sessions: sessions)
                        }
                        .padding(16)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                        
                        // Status Info Card
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Status")
                                .font(.headline)
                            
                            HStack(spacing: 8) {
                                Image(systemName: "circle.fill")
                                    .font(.caption2)
                                    .foregroundColor(.green)
                                Text("Ready to begin")
                                    .font(.body)
                                Spacer()
                            }
                            .padding(12)
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Spacer(minLength: 20)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
                
                Spacer()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: SettingsView()) {
                        Image(systemName: "gear")
                            .font(.body)
                            .foregroundColor(.primary)
                    }
                }
            }
        }
    }
}
