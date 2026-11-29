import SwiftUI

struct DashboardView: View {
    @State private var viewModel: DashboardViewModel
    @State private var showNewSessionSheet = false
    @State private var focusGoal = ""
    @State private var focusDuration: TimeInterval = 25 * 60
    
    init(dependencies: AppDependencies) {
        _viewModel = State(initialValue: DashboardViewModel(dependencies: dependencies))
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text("BlockScreen")
                        .font(.title)
                        .fontWeight(.bold)
                    Text("AI-Powered Focus Assistant")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Current Focus Session
                        if let session = viewModel.currentSession {
                            VStack(spacing: 16) {
                                Text("Active Focus Session")
                                    .font(.headline)
                                
                                VStack(spacing: 12) {
                                    Text(session.goal)
                                        .font(.title3)
                                        .fontWeight(.semibold)
                                    
                                    Text(viewModel.formatTime(session.remainingTime))
                                        .font(.system(size: 48, weight: .bold, design: .monospaced))
                                        .foregroundColor(.blue)
                                    
                                    if !session.blockedApps.isEmpty {
                                        VStack(alignment: .leading, spacing: 8) {
                                            Text("Blocked Apps:")
                                                .font(.caption)
                                                .foregroundColor(.gray)
                                            
                                            VStack(alignment: .leading) {
                                                ForEach(session.blockedApps) { app in
                                                    Text(app.name)
                                                        .font(.caption)
                                                }
                                            }
                                        }
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                                
                                Button(action: {
                                    Task {
                                        await viewModel.endFocusSession()
                                    }
                                }) {
                                    Text("End Session")
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(.red)
                            }
                            .padding()
                            .background(Color(.systemBlue).opacity(0.1))
                            .cornerRadius(16)
                        } else {
                            // Start Focus Session
                            VStack(spacing: 16) {
                                Text("Ready to focus?")
                                    .font(.headline)
                                
                                Button(action: { showNewSessionSheet = true }) {
                                    Label("Start Focus Session", systemImage: "play.circle.fill")
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(.blue)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                        }
                        
                        // Status Info
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Status")
                                .font(.headline)
                            
                            HStack {
                                Label("Loading...", systemImage: "circle.fill")
                                    .foregroundColor(.orange)
                                    .font(.caption)
                                Spacer()
                            }
                            .padding(12)
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Spacer()
                    }
                    .padding()
                }
                
                Spacer()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink(destination: SettingsView()) {
                        Image(systemName: "gear")
                    }
                }
            }
        }
        .sheet(isPresented: $showNewSessionSheet) {
            NewSessionSheet(
                goal: $focusGoal,
                duration: $focusDuration,
                isPresented: $showNewSessionSheet,
                onStart: {
                    Task {
                        await viewModel.startFocusSession(goal: focusGoal, duration: focusDuration)
                        showNewSessionSheet = false
                    }
                }
            )
        }
    }
}

struct NewSessionSheet: View {
    @Binding var goal: String
    @Binding var duration: TimeInterval
    @Binding var isPresented: Bool
    var onStart: () -> Void
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("New Focus Session")
                    .font(.headline)
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("What's your focus goal?")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    TextField("e.g., Complete project", text: $goal)
                        .textFieldStyle(.roundedBorder)
                }
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("Duration: \(formatTime(duration))")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Slider(value: $duration, in: 5*60...120*60, step: 60)
                }
                
                Button(action: onStart) {
                    Text("Start Focus Session")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(goal.trimmingCharacters(in: .whitespaces).isEmpty)
                
                Spacer()
            }
            .padding()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
            }
        }
    }
    
    private func formatTime(_ seconds: TimeInterval) -> String {
        let minutes = Int(seconds) / 60
        return "\(minutes)m"
    }
}

#if DEBUG
#Preview {
    DashboardView(dependencies: createMockDependencies())
}
#endif
