import FamilyControls
import SwiftUI

struct NewSessionView: View {
    @ObservedObject var sessions: FocusSessionStore
    @Environment(\.dismiss) private var dismiss
    @State private var goal = ""
    @State private var duration = 25.0
    @State private var selection = FamilyActivitySelection()
    @State private var picking = false
    @State private var errorMessage: String?

    var body: some View {
        Form {
            Section("Focus Goal") {
                TextField("What do you want to focus on?", text: $goal)
            }
            Section("Duration") {
                Text("\(Int(duration)) minutes")
                Slider(value: $duration, in: 5...120, step: 5)
                    .accessibilityLabel("Session duration")
                    .accessibilityValue("\(Int(duration)) minutes")
            }
            Section {
                ScreenTimeAccessView {
                    Button(selection.itemCount == 0 ? "Choose apps to block" : "Change selection (\(selection.itemCount))") {
                        picking = true
                    }
                }
                if selection.itemCount > 0 {
                    Button("Clear selection") { selection = FamilyActivitySelection() }
                }
            } header: {
                Text("App blocking")
            } footer: {
                Text("Leave the selection empty to use the focus timer on its own.")
            }
            Section {
                Button("Start Focus Session") {
                    do {
                        try sessions.startSession(FocusSession(
                            goal: goal.trimmingCharacters(in: .whitespacesAndNewlines),
                            duration: duration * 60,
                            activitySelection: selection.itemCount > 0 ? selection : nil
                        ))
                        dismiss()
                    } catch {
                        errorMessage = error.localizedDescription
                    }
                }
                .accessibilityIdentifier("startSession")
                .disabled(goal.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || sessions.currentSession != nil)
            }
        }
        .navigationTitle("New Session")
        .familyActivityPicker(isPresented: $picking, selection: $selection)
        .alert("Couldn’t start session", isPresented: Binding(
            get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } }
        )) { Button("OK") {} } message: { Text(errorMessage ?? "") }
    }
}
