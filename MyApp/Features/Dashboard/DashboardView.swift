import SwiftUI

struct DashboardView: View {
    let dependencies: AppDependencies
    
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
                        // Start Focus Session
                        VStack(spacing: 16) {
                            Text("Ready to focus?")
                                .font(.headline)
                            
                            NavigationLink(destination: NewSessionView()) {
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
                        
                        // Status Info
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Status")
                                .font(.headline)
                            
                            HStack {
                                Label("Ready to begin", systemImage: "circle.fill")
                                    .foregroundColor(.green)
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
    }
}

struct NewSessionView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 20) {
            Text("New Focus Session")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 12) {
                Text("What's your focus goal?")
                    .font(.caption)
                    .foregroundColor(.gray)
                
                TextField("e.g., Complete project", text: .constant(""))
                    .textFieldStyle(.roundedBorder)
            }
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Duration: 25m")
                    .font(.caption)
                    .foregroundColor(.gray)
                
                Slider(value: .constant(0.5))
            }
            
            Button(action: {}) {
                Text("Start Focus Session")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            
            Spacer()
        }
        .padding()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Back") {
                    dismiss()
                }
            }
        }
    }
}

#if DEBUG
#Preview {
    DashboardView(dependencies: createMockDependencies())
}
#endif
