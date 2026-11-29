import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            List {
                Section("Authorization") {
                    HStack {
                        Text("Screen Time Access")
                        Spacer()
                        Text("Pending")
                            .foregroundColor(.orange)
                            .font(.caption)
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
                            .foregroundColor(.secondary)
                            .font(.caption)
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}
