import SwiftUI
import Combine

struct DashboardView: View {
    let dependencies: AppDependencies
    
    var body: some View {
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
                            
                            NavigationLink(destination: NewSessionView()) {
                                HStack {
                                    Image(systemName: "play.circle.fill")
                                        .font(.title3)
                                    Text("Start Focus Session")
                                        .fontWeight(.semibold)
                                    Spacer()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .foregroundColor(.white)
                                .padding(.vertical, 12)
                                .padding(.horizontal, 16)
                                .background(Color.blue)
                                .cornerRadius(10)
                            }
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

class NewSessionViewModel: ObservableObject {
    @Published var focusGoal = ""
    @Published var durationMinutes: Double = 25
    
    var durationText: String {
        "\(Int(durationMinutes))m"
    }
}

struct NewSessionView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = NewSessionViewModel()
    
    var body: some View {
        Form {
            Section("Focus Goal") {
                TextField("What do you want to focus on?", text: $viewModel.focusGoal)
            }
            
            Section("Duration") {
                HStack(spacing: 16) {
                    Text(viewModel.durationText)
                        .font(.headline)
                        .frame(width: 40, alignment: .trailing)
                    
                    Slider(value: $viewModel.durationMinutes, in: 5...120, step: 5)
                        .accentColor(.blue)
                }
                .padding(.vertical, 4)
            }
            
            Section {
                Button(action: {}) {
                    HStack {
                        Image(systemName: "play.circle.fill")
                            .font(.body)
                        Text("Start Focus Session")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .foregroundColor(.white)
                    .padding(.vertical, 12)
                    .background(Color.blue)
                    .cornerRadius(8)
                }
                .buttonStyle(.plain)
                .listRowBackground(Color.clear)
            }
        }
        .navigationTitle("New Session")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel") {
                    dismiss()
                }
            }
        }
    }
}
