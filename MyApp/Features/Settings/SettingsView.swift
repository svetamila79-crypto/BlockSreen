import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            VStack {
                Text("Settings")
                    .font(.headline)
                    .padding()
                
                List {
                    Section("Authorization") {
                        HStack {
                            Text("Screen Time Access")
                            Spacer()
                            Text("Pending")
                                .foregroundColor(.orange)
                        }
                    }
                    
                    Section("Preferences") {
                        NavigationLink("Default Focus Duration") {
                            Text("25 minutes")
                        }
                        
                        Toggle("Notifications", isOn: .constant(true))
                        Toggle("Sound Effects", isOn: .constant(true))
                    }
                    
                    Section("About") {
                        HStack {
                            Text("Version")
                            Spacer()
                            Text("1.0.0")
                                .foregroundColor(.gray)
                        }
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    SettingsView()
}
