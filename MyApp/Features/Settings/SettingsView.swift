import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @AppStorage(UserPreferences.durationMinutesKey) private var defaultMinutes = UserPreferences.initialMinutes
    
    var body: some View {
        NavigationStack {
            List {
                Section("Authorization") {
                    ScreenTimeAccessView { EmptyView() }
                }
                
                Section("Preferences") {
                    VStack(alignment: .leading) {
                        LabeledContent("Default Focus Duration") { Text("\(Int(defaultMinutes)) minutes") }
                        Slider(value: $defaultMinutes, in: UserPreferences.minuteRange, step: UserPreferences.minuteStep)
                            .accessibilityLabel("Default focus duration")
                            .accessibilityValue("\(Int(defaultMinutes)) minutes")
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
