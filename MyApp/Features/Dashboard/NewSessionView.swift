import FamilyControls
import SwiftUI

struct NewSessionView: View {
    @ObservedObject var sessions: FocusSessionStore
    @State private var goal = ""
    @State private var duration = 25.0
    @State private var selection = FamilyActivitySelection()
    @State private var picking = false
    @State private var errorMessage: String?
    @FocusState private var editingGoal: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            LabeledContent("Duration") { Text("\(Int(duration)) minutes") }
            Slider(value: $duration, in: 5...120, step: 5)
                .accessibilityLabel("Session duration")
                .accessibilityValue("\(Int(duration)) minutes")

            Divider()
            LabeledContent("App blocking") {
                if selection.itemCount == 0 {
                    Text("Off")
                } else {
                    Text("\(selection.itemCount) selected")
                }
            }
            ScreenTimeAccessView {
                Button(selection.itemCount == 0 ? "Choose apps to block" : "Change selection") {
                    picking = true
                }
            }
            if selection.itemCount > 0 {
                Button("Clear selection") { selection = FamilyActivitySelection() }
            }

            Divider()
            VStack(alignment: .leading, spacing: 6) {
                Text("Focus goal (optional)")
                TextField("What do you want to focus on?", text: $goal)
                    .textFieldStyle(.plain)
                    .focused($editingGoal)
                    .padding(.horizontal, 12)
                    .frame(minHeight: 44)
                    .background(.background, in: RoundedRectangle(cornerRadius: 8))
                    .submitLabel(.done)
                    .onSubmit { editingGoal = false }
            }
            .contentShape(Rectangle())
            .simultaneousGesture(TapGesture().onEnded { editingGoal = true })

            Button {
                do {
                    try sessions.startSession(FocusSession(
                        goal: goal,
                        duration: duration * 60,
                        activitySelection: selection.itemCount > 0 ? selection : nil
                    ))
                } catch {
                    errorMessage = error.localizedDescription
                }
            } label: {
                Label("Start Focus Session", systemImage: "play.circle.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .accessibilityIdentifier("startSession")
            .disabled(sessions.currentSession != nil)
        }
        #if !targetEnvironment(simulator)
        .familyActivityPicker(isPresented: $picking, selection: $selection)
        #endif
        .alert("Couldn’t start session", isPresented: Binding(
            get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } }
        )) { Button("OK") {} } message: { Text(errorMessage ?? "") }
    }
}
