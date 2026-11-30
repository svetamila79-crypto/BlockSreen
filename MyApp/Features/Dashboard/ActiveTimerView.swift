import SwiftUI

struct ActiveTimerView: View {
    let session: FocusSession
    let endSession: () -> Void
    @State private var showingSettings = false

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 16) {
                    Spacer(minLength: 12)
                    Text(session.goal ?? "Focus session")
                        .font(.title.bold())
                        .foregroundStyle(.blue)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)

                    Text(timerInterval: session.startTime...session.endTime, countsDown: true)
                        .font(.system(size: min(geometry.size.width * 0.28, geometry.size.height * 0.25),
                                      weight: .medium, design: .rounded))
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .accessibilityIdentifier("countdown")

                    Group {
                        if (session.activitySelection?.itemCount ?? 0) > 0 {
                            Label("App blocking on", systemImage: "shield.fill")
                        } else {
                            Label("Timer only", systemImage: "timer")
                        }
                    }
                    .foregroundStyle(.secondary)
                    Spacer(minLength: 12)
                    Button("End Session", role: .destructive, action: endSession)
                        .buttonStyle(.bordered)
                        .buttonBorderShape(.capsule)
                        .controlSize(.large)
                }
                .padding(24)
                .frame(minHeight: geometry.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button {
                showingSettings = true
            } label: {
                Text("Settings")
                    .frame(minWidth: 88, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .frame(maxWidth: .infinity)
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView()
        }
        .background {
            LinearGradient(colors: [Color.blue.opacity(0.12), Color(uiColor: .systemBackground)],
                           startPoint: .top, endPoint: .center)
                .ignoresSafeArea()
        }
    }
}
