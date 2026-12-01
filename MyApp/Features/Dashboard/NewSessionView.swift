import FamilyControls
import SwiftUI

struct NewSessionView: View {
    @ObservedObject var sessions: FocusSessionStore
    @State private var goal = ""
    @AppStorage(UserPreferences.durationMinutesKey) private var defaultMinutes = UserPreferences.initialMinutes
    @State private var sessionMinutes: Double?
    @State private var selection = FamilyActivitySelection()
    @State private var picking = false
    @State private var errorMessage: String?
    @FocusState private var editingGoal: Bool

    private var duration: Double { sessionMinutes ?? defaultMinutes }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            LabeledContent("Duration") { Text("\(Int(duration)) minutes") }
            Slider(value: Binding(get: { duration }, set: { sessionMinutes = $0 }),
                   in: UserPreferences.minuteRange, step: UserPreferences.minuteStep)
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
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                    .onTapGesture { editingGoal = true }
                TextField("What do you want to focus on?", text: $goal)
                    .textFieldStyle(.plain)
                    .focused($editingGoal)
                    .padding(.horizontal, 12)
                    .frame(minHeight: 44)
                    .background {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(.background)
                            .onTapGesture { editingGoal = true }
                    }
                    .submitLabel(.done)
                    .onSubmit { editingGoal = false }
            }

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
        .onChange(of: defaultMinutes) { _, _ in sessionMinutes = nil }
        #if !targetEnvironment(simulator)
        .familyActivityPicker(isPresented: $picking, selection: $selection)
        #endif
        .alert("Couldn’t start session", isPresented: Binding(
            get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } }
        )) { Button("OK") {} } message: { Text(errorMessage ?? "") }
    }
}
